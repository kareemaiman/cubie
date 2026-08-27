# Workflow 1: App Initialization & Lifecycle Management

## Graphical Flowchart

```mermaid
flowchart TD
    Start([main.dart Executed]) --> InitBinding[WidgetsFlutterBinding.ensureInitialized]
    
    InitBinding --> AttachErrHandler1[Attach FlutterError.onError Global Handler]
    AttachErrHandler1 --> AttachErrHandler2[Attach PlatformDispatcher.instance.onError Global Handler]
    
    AttachErrHandler2 --> ConfigInit[AppConfig.initialize]
    ConfigInit --> RunApp[runApp: RubiksSolverApp]
    
    RunApp --> InitProviders[MultiProvider: Instantiate ScannerProvider]
    InitProviders --> LaunchHome[Launch CameraScannerScreen]
    
    LaunchHome --> CamInit{Initialize Camera Hardware}
    CamInit -- Success --> StartStream[Start Image Stream: YUV420]
    CamInit -- No Hardware / Permission Denied --> ShowCamErr[Set _cameraError State Banner]
    
    subgraph Lifecycle Monitoring ["WidgetsBindingObserver"]
        AppPaused[App Inactive / Paused] --> DisposeCam[Dispose CameraController & Set _isCameraInitialized = false]
        AppResumed[App Resumed] --> ReinitCam[_initializeCamera: Re-acquire back camera & start stream]
    end
```

---

## Detailed Error Diagnostics & Root Causes

### 1. Camera Initialization Failure / Null Camera Controller
* **Symptom:** App hangs on loading indicator or displays red banner `"No camera hardware detected."` or `"Camera access error:..."`.
* **Root Cause in Code:** In `CameraScannerScreen._initializeCamera()` ([camera_scanner_screen.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/presentation/screens/camera_scanner_screen.dart#L50-L112)):
  - Device platform lacks back-facing camera or camera permissions are denied by the OS.
  - Calling `availableCameras()` returns an empty list or throws a `CameraException`.
* **Prevention / Mitigation:** Use manual fallback mode (`ManualInputScreen`) accessible via the grid button in the app bar.

### 2. Camera Lifecycle Crash on App Backgrounding
* **Symptom:** App crashes or freezes when user switches apps or lock screen engages while camera stream is active.
* **Root Cause in Code:** In `_CameraScannerScreenState.didChangeAppLifecycleState()` ([camera_scanner_screen.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/presentation/screens/camera_scanner_screen.dart#L36-L48)):
  - If camera controller is not properly disposed when `AppLifecycleState.paused` fires, the underlying native hardware camera lock isn't released.
  - When app resumes, calling `controller.initialize()` on an already locked hardware instance throws `CameraException(cameraPermission, "Camera is already in use")`.
