# StudyMate

Üniversite öğrencilerinin ders kategorilerine göre çalışma grupları bulabildiği, oluşturabildiği, katılabildiği ve ortak çalışma notlarını yönetebildiği full-stack **Flutter + Node.js/Express + MongoDB Atlas** uygulaması.

## Mimari

```text
Flutter App  <── HTTP / JSON + JWT ──>  Node.js / Express API (Render)  <── Mongoose ──>  MongoDB Atlas
```

## Özellikler

- **Kimlik Doğrulama & Yetkilendirme:** Kayıt, giriş, çıkış, JWT tabanlı oturum yönetimi (`flutter_secure_storage`) ve sahiplik tabanlı düzenleme/silme kontrolü (`403 Forbidden`).
- **Çalışma Grupları CRUD:** Oluşturma, listeleme, kategori filtreleme, arama, düzenleme, silme ve katılma/ayrılma.
- **Grup İçi Çalışma Notları / Görevler:** Üyeler arasında paylaşılan görev ekleme, tamamlandı işaretleme ve silme.
- **Responsive Arayüz:** Mobil (`NavigationBar` + liste) ve tablet/web (`NavigationRail` + grid) uyumlu Material 3 tasarım.
- **Güvenlik & Hata Yönetimi:** `bcryptjs` şifre hash'leme, `helmet`, `cors`, ortam değişkenleri, merkezi hata yakalama ve kullanıcı dostu hata mesajları.

## Teknolojiler

- **Frontend:** Flutter, Dart, Material 3, `http`, `flutter_secure_storage`, `ChangeNotifier`
- **Backend:** Node.js, Express, Mongoose, `bcryptjs`, `jsonwebtoken`, `helmet`, `cors`, `dotenv`
- **Veritabanı & Hosting:** MongoDB Atlas & Render

## API Adresi (Render)

Backend **Render** üzerinde barındırılmaktadır (`render.yaml`).

- **Canlı API:** `https://studymate-api-setn.onrender.com/api`
- **Sağlık Kontrolü:** `https://studymate-api-setn.onrender.com/api/health`

### Başlıca Endpoint'ler

| Metot                    | Endpoint                        | Açıklama                                       |
| ------------------------ | ------------------------------- | ---------------------------------------------- |
| `GET`                    | `/api/health`                   | Sunucu sağlık kontrolü                         |
| `POST`                   | `/api/auth/register`            | Yeni kullanıcı kaydı                           |
| `POST`                   | `/api/auth/login`               | Kullanıcı girişi (JWT)                         |
| `GET` / `PUT`            | `/api/auth/me`                  | Profil görüntüleme / güncelleme                |
| `GET` / `POST`           | `/api/groups`                   | Grupları listeleme / oluşturma                 |
| `GET` / `PUT` / `DELETE` | `/api/groups/:id`               | Grup detayı / güncelleme / silme (sahip/admin) |
| `POST`                   | `/api/groups/:id/toggle-join`   | Gruba katılma / ayrılma                        |
| `GET` / `POST`           | `/api/groups/:id/notes`         | Çalışma notlarını listeleme / ekleme           |
| `PATCH` / `DELETE`       | `/api/groups/:id/notes/:noteId` | Not güncelleme / silme                         |

## Kurulum ve Çalıştırma

### 1. Backend'i Render'a Deploy Etme

Repo kökünde bulunan `render.yaml` dosyası ile **Render → New + → Blueprint** (veya **Web Service**, `Root Directory: backend`, `Build: npm install`, `Start: npm start`) oluşturup aşağıdaki ortam değişkenlerini tanımlayın:

- `MONGO_URI` — MongoDB Atlas bağlantı adresiniz
- `JWT_SECRET` — Güçlü rastgele anahtar
- `JWT_EXPIRES_IN` — `7d`
- `CORS_ORIGIN` — `*`

_(İsteğe bağlı olarak yerelde çalıştırmak için `backend/.env.example` dosyasını `backend/.env` olarak kopyalayıp `cd backend && npm install && npm start` komutlarını çalıştırabilirsiniz.)_

### 2. Flutter Uygulamasını Çalıştırma

Uygulama varsayılan olarak canlı Render API'sine (`https://studymate-api-setn.onrender.com/api`) bağlıdır:

```powershell
flutter pub get
flutter run -d chrome   # veya Android Emulator / gerçek telefon için: flutter run
```

_(İsteğe bağlı olarak yerel backend ile çalıştırmak için: `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:5000/api`)_
