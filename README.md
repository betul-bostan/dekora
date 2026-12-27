# DEKORA

DEKORA is a Flutter application for planning event decorations. Customers can analyze a room photo, arrange decor, save designs on the device, and preview a composition in augmented reality on supported Android devices. Organizers can extract product cutouts from photos and maintain a local catalog.

## Architecture

| Component | Implementation |
|---|---|
| Mobile UI and storage | Flutter and Dart, with local JSON design and catalog records |
| Room analysis | Local FastAPI service using SegFormer-B0 for semantic segmentation, YOLO11n for common objects, and YOLOE-11s with prepared prompts for additional decor |
| Product extraction | SAM ViT-B uses automatic candidates and user-provided regions to produce transparent cutouts |
| Editing | Region masks and a Flutter fragment shader preserve texture and transparency during color changes |
| Empty-room preview | OpenCV and NumPy use source-image geometry, lighting and Fourier texture synthesis. Insufficient evidence triggers a return to the original photo. |
| AR | ARCore tracks horizontal surfaces and anchors the composition. Filament renders the transparent panel. |

Analysis and segmentation run on the Mac. The Android app connects to the local service over USB using ADB reverse. Camera access and a compatible ARCore installation are required for live AR.

## Installation and evidence

- [Turkish installation and user guide](docs/kurulum-ve-kullanim.md)
- [Pre-delivery report](docs/teslim-oncesi-rapor.md)
- [Room-analysis service and model setup](experiments/room-analysis/README.md)

The delivery APK uses Android release mode and the existing development signing key. Its explicit delivery package ID allows a clean installation beside the existing app. The APK is an ARM64 handoff build configured for the USB-connected Mac service.

## Limitations and licenses

Occluded textures are estimated. Detection and recoloring depend on image quality and available masks. AR placement requires a well-lit, textured surface. Physical dimensions and model accuracy cannot be inferred from uncalibrated photos alone.

The vendored AR plugin is MIT licensed. Model checkpoints and visual assets have separate license terms. See the [plugin license](third_party/ar_flutter_plugin_plus/LICENSE), [model notes](experiments/room-analysis/REPORT.md#kapsam-ve-modeller), [visual sources](docs/gorsel-kaynaklari.md), and [gold panel attribution](assets/decor/ATTRIBUTION.md). Model weights, local photos, user backups and credentials are kept outside Git.
