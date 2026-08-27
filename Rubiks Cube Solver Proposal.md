---
title: "Rubik's Cube Camera Solver Mobile App"
tags:
  - project
  - proposal
  - flutter
  - computer-vision
  - yolo
  - ai
  - mobile
status: Proposed
date_created: 2026-08-09
last_updated: 2026-08-09
author: Kareem
priority: High
tech_stack:
  - Flutter / Dart
  - YOLOv8 / YOLOv11 (PyTorch -> TFLite)
  - OpenCV / camera package
  - Kociemba Solving Algorithm
  - Flutter 3D / CustomPainter
---

# 🚀 Project Proposal: Rubik's Cube Camera Solver Mobile App

> [!INFO] Project Summary
> **Status:** Proposed  
> **Author:** Kareem  
> **Date:** 2026-08-09  
> **Priority:** High  
> **Tech Stack:** Flutter, Dart, YOLOv8 (TFLite), OpenCV, Kociemba Two-Phase Algorithm  

---

## 1. Executive Summary
This project is a mobile application built with **Flutter** that enables users to solve any standard 3x3 Rubik's Cube effortlessly. By leveraging the phone's camera and a fine-tuned **YOLO vision model** optimized for mobile edge inference (TFLite/ONNX), the app automatically scans and identifies the colors on all six faces of the cube. Once scanned, an optimal solving algorithm (Kociemba Two-Phase Algorithm) calculates the shortest solution sequence and presents step-by-step visual move instructions (e.g., U, R', F2) overlaid with 3D/2D interactive animations.

---

## 2. Problem Statement & Motivation
- **The Problem:** Beginners often struggle to learn complex Rubik's Cube algorithms (CFOP/Roux/Layer-by-Layer) or manually input cube state matrices into online solvers, which is tedious and error-prone.
- **The Solution:** A seamless camera-based scanner that automatically captures cube faces in real-time, validates color state accuracy, and guides the user visually through each move to completion.
- **Target Audience:** Rubik's Cube hobbyists, beginners wanting to solve an unsolved cube, and mobile app developers interested in AI/CV mobile integrations.

---

## 3. Goals & Objectives
- [ ] **Primary Goal:** Build a responsive Flutter application capable of scanning all 6 faces of a 3x3 Rubik's Cube using a fine-tuned YOLO model and providing 100% accurate solution steps.
- [ ] **Secondary Objective 1:** Achieve real-time on-device AI inference with < 50ms latency per camera frame using quantized TFLite models.
- [ ] **Secondary Objective 2:** Render an interactive 3D/2D visual move viewer allowing step-by-step playback, speed control, and move rewind.

---

## 4. Proposed Solution & System Architecture

### High-Level Architecture
1. **Camera Capture & Overlay:** Real-time camera feed with a grid overlay guiding the user to align each cube face.
2. **Vision & State Parser Engine:** Frame pipeline running a fine-tuned YOLO model to detect 9 facelet color tiles per side (White, Yellow, Red, Orange, Blue, Green) under varying lighting conditions.
3. **State Validation:** Verifies that the scanned cube state has valid piece counts (9 of each color, valid corner/edge parity) before solving.
4. **Solving Engine:** Uses Kociemba's Two-Phase Algorithm to yield an optimal solution ($\le 20$ moves).
5. **Interactive UI Guide:** Animates the calculated moves in order with clear directional arrows and 3D cube model rotations.

### Tech Stack & Tools
| Component | Technology / Tool | Purpose |
| :--- | :--- | :--- |
| **Frontend UI** | Flutter / Dart | Cross-platform mobile framework (iOS & Android) |
| **Camera & Video** | `camera` package + `flutter_vision` / `tflite_flutter` | Real-time image stream acquisition & model binding |
| **Computer Vision AI** | YOLOv8 / YOLOv11 Nano (fine-tuned) | Object detection & color sticker classification |
| **Image Preprocessing** | OpenCV (`opencv_dart`) | Color space transformation (HSV/LAB filtering) & perspective warping |
| **Solver Algorithm** | Kociemba Algorithm (C++/Dart wrapper) | Solves 3x3 cube state in minimal moves ($\le 20$ moves) |
| **3D Rendering** | Flutter `CustomPainter` / Three.js webview or `flutter_cube` | Interactive 3D visualization of move steps |

### Data Flow & System Pipeline
```mermaid
graph TD
    A[Camera Stream] --> B[Frame Preprocessing & Grid Alignment]
    B --> C[YOLOv8 TFLite Model Inference]
    C --> D[Extract 6-Face Matrix 54 Facelets]
    D --> E{Cube State Valid?}
    E -- No: Missing/Duplicate Colors --> F[Prompt User to Rescan Specific Face]
    E -- Yes: Valid Matrix --> G[Kociemba Two-Phase Solver]
    G --> H[Generate Solution Move Sequence e.g. R U R' U']
    H --> I[Interactive 3D Visual Move Instructions]
```

---

## 5. Scope & Key Features

### In-Scope (Must Have)
- [ ] **Guided 6-Face Camera Scanner:** Visual bounding box overlay showing face scan progress (Top, Front, Bottom, Back, Left, Right).
- [ ] **Fine-Tuned YOLO Color & Tile Detector:** High accuracy detection under standard room lighting.
- [ ] **Cube State Validation:** Detects illegal cube configurations and prompts instant rescan of invalid faces.
- [ ] **Optimal Solution Generator:** Fast solving algorithm producing move strings (Singmaster notation).
- [ ] **Interactive Visual Move Guide:** Step-by-step player with "Next Move", "Previous Move", "Play/Pause", and speed adjustments.
- [ ] **Offline Execution:** Entire model inference and solving pipeline runs on-device without internet access.

### Out-of-Scope (Future Enhancements)
- Multi-size cube support (2x2, 4x4, 5x5 Megaminx).
- Speedcubing timer & solver stats tracker.
- AR (Augmented Reality) 3D overlay directly onto the live camera preview.

---

## 6. Development Roadmap & Milestones

### Phase 1: Data Collection & YOLO Model Training
- [ ] Gather dataset of Rubik's Cube facelets across diverse lighting, angles, and cube brands.
- [ ] Label dataset (White, Yellow, Red, Orange, Blue, Green facelet classes).
- [ ] Train YOLOv8 Nano model in PyTorch; export & quantize to `.tflite` format.

### Phase 2: Solving Engine & State Validation Core
- [ ] Implement/integrate Kociemba solver in Dart/C++.
- [ ] Build cube state validator (check for 9 stickers per color, valid facelet parity).
- [ ] Create unit test suite verifying solver output against benchmark scrambles.

### Phase 3: Flutter Application & Camera Integration
- [ ] Scaffold Flutter application architecture.
- [ ] Integrate camera stream and load `.tflite` model using GPU/NPU acceleration.
- [ ] Build 6-side scan workflow UI with audio/haptic feedback on face capture.

### Phase 4: Visual Move Guide & Final Polish
- [ ] Build 3D interactive cube model / 2D directional move widget.
- [ ] Conduct end-to-end testing with physical Rubik's Cubes.
- [ ] Optimize camera frame rate and memory footprint.

---

## 7. Risks & Mitigation Strategies

| Risk | Potential Impact | Mitigation Strategy |
| :--- | :--- | :--- |
| **Lighting & Reflection Glare** | High - May misclassify colors (e.g. White vs. Yellow, Red vs. Orange) | Augment training dataset with varying brightness/reflections; combine YOLO predictions with HSV color range fallback. |
| **Mobile Inference Latency** | Medium - Frame lag on lower-end devices | Quantize YOLO model to INT8 precision; run inference on 1 out of every 3-5 camera frames. |
| **User Scanning Out of Order** | Medium - Invalid cube matrix state | Implement strict face orientation prompts (e.g., "Hold White on Top, Red in Front"). |

---

## 8. Success Metrics
- **Scanning Accuracy:** $\ge 95\%$ first-time facelet classification accuracy across standard room lighting.
- **Inference Speed:** Real-time processing at $\le 40\text{ ms}$ per frame on mid-range devices.
- **Solution Efficiency:** Solution generated in $\le 1\text{ second}$ with $\le 22$ total moves.

---

## 9. Related Notes & References
- [[Projects Index|📁 Back to Projects Index]]
- [[Project Proposal Template|📋 Project Proposal Template]]
- OpenCV Flutter documentation
- Kociemba Two-Phase Algorithm reference
