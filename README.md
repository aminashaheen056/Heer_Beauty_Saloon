# HEER Beauty Saloon 💇‍♀️

**A Flutter-Based Beauty Salon Management Application**

## 1. Project Overview

HEER Beauty Saloon is a mobile application developed using Flutter and Firebase to simplify beauty salon management and improve the customer booking experience.

The application provides separate interfaces and functionalities for customers and salon management staff. Customers can explore salon services, manage their appointments, and access their profiles, while authorized administrators can manage salon operations through the admin panel.

## 2. Objectives

- Provide a convenient online salon booking experience.
- Digitize salon service and appointment management.
- Provide role-based access for customers and salon staff.
- Store and manage application data using Firebase.
- Improve communication and organization between customers and salon management.

## 3. Main Features

### Customer Module
- Customer registration and login.
- Browse salon service categories.
- View service details.
- Book salon appointments.
- View and manage appointments.
- Add services to favourites.
- Manage customer profile.

### Admin Module
- Secure admin authentication.
- Role-based access control.
- Manage salon services and categories.
- Manage staff information.
- Manage appointments.
- View appointment details.
- Manage salon operations according to assigned permissions.

### Additional Features
- Firebase Authentication.
- Cloud Firestore database integration.
- Firebase security rules.
- Structured application architecture.
- Responsive Flutter user interface.

## 4. Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Firebase Security Rules | Database access control |
| Android Studio | Development environment |
| Git & GitHub | Version control and collaboration |

## 5. Project Architecture

The application follows a structured and modular development approach.

- **Models:** Represent application data.
- **Services:** Handle backend and Firebase operations.
- **Screens:** Display application interfaces.
- **Authentication:** Controls user access.
- **Admin Module:** Handles salon management functionality.
- **Customer Module:** Handles customer-facing functionality.

## 6. Project Structure

```text
heer_beauty_saloon/
│
├── android/
├── ios/
├── assets/
├── lib/
│   ├── admin/
│   ├── customer/
│   ├── models/
│   ├── services/
│   └── main.dart
│
├── test/
├── pubspec.yaml
├── firebase.json
├── firestore.rules
└── README.md
```

## 7. Installation and Setup

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio
- Firebase project configuration

### Steps

1. Clone the repository:

```bash
git clone https://github.com/aminashaheen056/Heer_Beauty_Saloon.git
```

2. Navigate to the project directory:

```bash
cd Heer_Beauty_Saloon
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

**Note:** Firebase configuration and authorized access are required for backend functionality.

## 8. Testing

The project has been checked using Flutter development tools.

- Flutter Analyze: 0 errors and 0 warnings.
- Flutter Tests: 17 tests passed.

## 9. Project Status

The application is developed as an academic Mobile Application Development (MAD) project.


## 11. Repository

[HEER Beauty Saloon – GitHub Repository](https://github.com/aminashaheen056/Heer_Beauty_Saloon)

---

*HEER Beauty Saloon – Making Salon Management Smarter and Easier.*
