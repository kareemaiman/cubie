# Workflow 2: Camera Stream Ingestion & Real-Time Color Segmentation

## Graphical Flowchart

```mermaid
flowchart TD
    CamStream([Camera Image Stream: CameraImage]) --> LockCheck{Is Stream Busy? _isProcessingStream}
    LockCheck -- Yes --> DropFrame[Drop Frame / Skip Processing]
    LockCheck -- No --> SetLock[Set _isProcessingStream = true]
    
    SetLock --> YuvSample[YUVColorSampler.sample3x3Grid]
    
    subgraph Dual-Algorithm Consensus Vision Pipeline
        ConvertRGB --> Alg1[Algorithm 1: HSVColorSegmenter.classifyRGB]
        ConvertRGB --> Alg2[Algorithm 2: LabColorSegmenter.classifyRGB]
        
        Alg1 --> EvaluateConsensus[DualVisionConsensusEngine.evaluateConsensus]
        Alg2 --> EvaluateConsensus
        
        EvaluateConsensus --> CheckAgreement{Do HSV and LAB predictions agree?}
        CheckAgreement -- Yes (100% Match) --> HighConfidence[Return High-Confidence Agreed CubeColor]
        CheckAgreement -- No (Disagreement) --> ArbitrateCIE[Arbitrate via Minimum CIE76 Delta-E Distance & Log Alert]
        ArbitrateCIE --> ReturnResolved[Return Resolved Best-Match CubeColor]
    end
    
    HighConfidence --> UpdateLiveState[Set _liveSampledColors State]
    ReturnResolved --> UpdateLiveState
    
    UpdateLiveState --> ClearLock[Set _isProcessingStream = false]
    ClearLock --> PaintOverlay[CameraOverlayGridPainter Paints 3x3 Color Previews]
```

---

## Detailed Error Diagnostics & Root Causes

### 1. Dual-Algorithm Arbitration Logging & Disagreement Prevention
* **Symptom:** Disagreement between color detection algorithms under warm or glare lighting.
* **Root Cause in Code:** In `DualVisionConsensusEngine.evaluateConsensus()` ([dual_vision_consensus_engine.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/vision/consensus/dual_vision_consensus_engine.dart)):
  - Runs 2 independent color classifiers in parallel: Algorithm 1 (Adaptive HSV Range Classifier) and Algorithm 2 (CIELAB $L^*a^*b^*$ Perceptual Space Classifier).
  - If algorithms disagree (e.g. HSV predicts Orange but LAB predicts Red), CIE76 Delta-E distance metrics arbitrate the tie with high perceptual accuracy and log an audit message.

### 1. White vs. Yellow / Red vs. Orange Color Misclassification
* **Symptom:** Live overlay preview shows wrong colors for stickers (e.g. Yellow detected as White, Red detected as Orange).
* **Root Cause in Code:** In `HSVColorSegmenter.classifyRGB()` ([hsv_color_segmenter.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/vision/hsv/hsv_color_segmenter.dart#L55-L112)):
  - Bright warm indoor lighting increases the RGB values of white stickers, causing saturation to rise above `0.28`, which fails the `WhiteCheck` and falls into `Yellow` or `Orange`.
  - Glare/reflections on glossy plastic cube stickers skew the YUV color space, causing RGB Euclidean fallback to select the nearest centroid incorrectly.
* **Fix / Workaround:** Ensure even, neutral lighting and align stickers directly inside the 9 grid boxes. Use the inline Manual Color Override (`ManualColorPickerDialog`) to correct misclassified facelets before validating.

### 2. YUV Plane Buffer Range Error / Camera Stream Crash
* **Symptom:** Uncaught exception in log: `RangeError (index): Invalid value: Not in inclusive range 0..N`.
* **Root Cause in Code:** In `YUVColorSampler.sample3x3Grid()` ([yuv_color_sampler.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/vision/hsv/yuv_color_sampler.dart)):
  - Different mobile camera hardware implementations use varying row strides and pixel strides for U and V planes.
  - Index calculation without strict bounds checking can read past the end of the U/V byte buffers.
