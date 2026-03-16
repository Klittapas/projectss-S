# Smart Vision Journal (Note + OCR + AI Summary)

แอป Note แบบ Offline-first ที่ผู้ใช้สามารถ **ถ่ายรูป/เลือกรูป** แล้วใช้ **Google ML Kit (Text Recognition)** แปลงเป็นข้อความ จากนั้นกดปุ่ม **สรุปข้อความด้วย AI** (มีทั้งโหมดเรียก API จริง และโหมดจำลอง) และบันทึกเก็บในฐานข้อมูลในเครื่อง

## ฟีเจอร์หลัก

- **Notes (Offline-first)**: เพิ่ม/ดูรายการโน้ต เก็บข้อมูลลง SQLite (sqflite)
- **OCR จากรูป (On-device ML)**: ใช้ `google_mlkit_text_recognition` ดึงข้อความจากรูปใส่ฟอร์ม (ทำงานบน Android/iOS)
- **AI Summary (LLM Call)**: ปุ่ม “สรุปข้อความด้วย AI”
  - โครงสร้างเรียกผ่าน `dio`
  - มี caching ด้วย Hive
  - ถ้าเรียก API ไม่สำเร็จ จะ fallback เป็น “สรุปแบบจำลอง” เพื่อเดโมได้
- **Routing**: ใช้ `auto_route`
- **State Management**: ใช้ `flutter_riverpod`
- **DI**: ใช้ `get_it`
- **Settings**: เก็บธีม Light/Dark ด้วย `SharedPreferences`
- **Animations**:
  - Implicit: `AnimatedSwitcher` ในหน้า List
  - Explicit: `Hero` ตอนเปิดดูรายละเอียดโน้ต

## สถาปัตยกรรม (ย่อ)

- `lib/src/features/note/domain`: Entity/Repository interface/Use cases
- `lib/src/features/note/data`: Local DB (sqflite) + Remote AI datasource + Repository impl
- `lib/src/features/note/presentation`: UI + Riverpod notifiers
- `lib/src/core`: DI, Theme, Network, init database factory (web/desktop)

## Requirements ที่เกี่ยวข้องกับแพลตฟอร์ม (สำคัญมาก)

### OCR (ML Kit) ใช้ได้ที่ไหน?

- **Android / iOS**: ใช้ได้ (On-device ML Kit)
- **Web (Chrome)**: ML Kit package นี้ไม่รองรับ → OCR จะไม่ทำงาน
- **macOS/Windows/Linux**: ML Kit package นี้ไม่รองรับ → OCR จะไม่ทำงาน

> ถ้าจะสาธิต “เอารูปให้ดูแล้วแปลงเป็นข้อความ” ให้รันบน Android Emulator/Device หรือ iOS Simulator/Device เท่านั้น

### Local DB (sqflite) บน Web

โปรเจกต์นี้ตั้งค่าให้ `sqflite` ใช้ WASM ผ่าน `sqflite_common_ffi_web` แล้ว  

## การตั้งค่า `.env`

ไฟล์ `.env` ถูกโหลดด้วย `flutter_dotenv` (ถูกใส่ไว้ใน assets แล้ว)  
สร้างไฟล์ `.env` ที่ root โปรเจกต์ (ห้าม commit key จริงขึ้น GitHub)

ตัวอย่าง:

```env
LLM_BASE_URL=https://generativelanguage.googleapis.com
LLM_API_KEY=MOCK_KEY_FOR_DEMO_ONLY
```

หมายเหตุ:
- ถ้าคุณมี API key จริงและเปิดใช้บริการเรียบร้อย สามารถใส่ค่าจริงได้
- ถ้า API เรียกไม่ผ่าน แอปจะ fallback เป็น “สรุปแบบจำลอง” เพื่อเดโมได้

## วิธีรันโปรเจกต์

ติดตั้ง dependencies:

```bash
flutter pub get
```

รันบน Web:

```bash
flutter run -d chrome
```

รันบน Android Emulator/Device:

```bash
flutter devices
flutter run -d <deviceId>
```

รันบน iOS Simulator:

```bash
flutter run -d "iPhone 16"
```

## วิธีใช้งาน (Flow)

1. กดปุ่ม **เพิ่มโน้ตจากรูป**
2. กรอก **หัวข้อ**
3. กด **ถ่ายรูป & แปลงเป็นข้อความ** (Android/iOS เท่านั้น) หรือพิมพ์ข้อความเอง
4. กด **สรุปข้อความด้วย AI** → จะได้สรุป (API จริง หรือแบบจำลอง)
5. กด **บันทึกโน้ต** → กลับหน้า List และเห็นโน้ตใหม่ทันที

## โค้ดส่วนสำคัญ

- **OCR**: `lib/src/features/note/presentation/pages/note_form_page.dart`
- **AI summary**: `lib/src/features/note/data/datasources/note_remote_ai_data_source.dart`
- **Local DB**: `lib/src/features/note/data/datasources/note_local_data_source.dart`
- **List state**: `lib/src/features/note/presentation/state/note_list_notifier.dart`

