# Pose Estimation — ตรวจจับท่าทางมนุษย์แบบเรียลไทม์

[![CI](https://github.com/wongsarat7006-lang/Pose-Estimation-/actions/workflows/ci.yml/badge.svg)](https://github.com/wongsarat7006-lang/Pose-Estimation-/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

แอป Flutter ที่ใช้กล้องของอุปกรณ์ตรวจจับท่าทางร่างกาย (pose landmarks) แบบเรียลไทม์ด้วย
[Google ML Kit Pose Detection](https://pub.dev/packages/google_mlkit_pose_detection) วาดโครงกระดูก
ทับภาพจากกล้องสด พร้อมอธิบายท่าทางที่ตรวจพบเป็นภาษาไทย

## ฟีเจอร์

- สตรีมภาพจากกล้องแบบเรียลไทม์ (`camera` plugin) แล้วส่งแต่ละเฟรมเข้า ML Kit Pose Detector
- วาดจุด landmark ของร่างกาย (ไหล่ ศอก ข้อมือ สะโพก เข่า ข้อเท้า) และเส้นเชื่อมข้อต่อทับภาพกล้อง
- จำแนกท่าทางเบื้องต้นจากตำแหน่ง landmark เช่น ยกมือซ้าย/ขวา/ทั้งสองข้าง, คุกเข่า, ก้มตัว, ยืนตรง
- ขอสิทธิ์กล้อง (`permission_handler`) และแสดงสถานะกำลังประมวลผลระหว่างรอผลตรวจจับ

## โครงสร้างโค้ดหลัก (`lib/main.dart`)

| ส่วน | หน้าที่ |
|---|---|
| `PoseDetectionScreen` | จัดการ camera controller, stream ภาพเข้า `PoseDetector`, เก็บ state ท่าทางล่าสุด |
| `describePose()` | รับ `Pose` 1 ท่า แล้วแปลตำแหน่ง landmark เป็นคำอธิบายภาษาไทย |
| `PosePainter` | `CustomPainter` วาดจุด + เส้นโครงกระดูกทับ `CameraPreview` |

## เริ่มต้นใช้งาน

ต้องมี [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>=3.4.0`) และอุปกรณ์/emulator ที่มีกล้อง

```bash
flutter pub get
flutter run
```

แอปจะขอสิทธิ์กล้องตอนเปิดครั้งแรก — ต้องอนุญาตก่อนจึงจะเริ่มสตรีมภาพและตรวจจับท่าทางได้

### รันเทส

```bash
flutter analyze
flutter test
```

`test/widget_test.dart` ครอบคลุม logic ของ `describePose()` (ไม่ต้องใช้กล้อง/อุปกรณ์จริง)

## ข้อจำกัด

- `describePose()` ตัดสินท่าทางจากกฎเปรียบเทียบตำแหน่ง landmark ง่าย ๆ (ไม่ใช่โมเดลจำแนกท่าทาง) — ครอบคลุมแค่ไม่กี่ท่าตามที่กำหนดไว้ในโค้ด
- ต้องมีกล้องจริงและสิทธิ์การเข้าถึงกล้อง รันบน CI/emulator ที่ไม่มีกล้องไม่ได้สำหรับส่วน UI

## License

โปรเจคนี้เผยแพร่ภายใต้ [MIT License](LICENSE)
