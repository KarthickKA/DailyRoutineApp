# Daily Routine App 🚀

A full-stack mobile application for managing daily tasks, challenges, and tracking streaks. Built with **Spring Boot** backend and **Flutter** frontend.

## Features

✅ **User Authentication**
- User registration and login with JWT token-based authentication
- Secure password encryption using BCrypt
- Token storage in SharedPreferences

✅ **Task Management**
- Create, read, update, and delete tasks
- Mark tasks as completed
- User-specific task filtering (each user sees only their tasks)
- Task statistics (total, completed, pending)

✅ **Daily Challenges**
- Random daily challenge assignment
- Challenge completion tracking
- Challenge statistics per user

✅ **Streak System**
- Track current and longest streaks
- Automatic streak calculation based on challenge completion

✅ **User Profile**
- View user information
- Display task and streak statistics
- Logout functionality

✅ **Responsive UI**
- Material Design for Flutter frontend
- Intuitive navigation between screens
- Loading states and error handling

## Tech Stack

### Backend
- **Framework**: Spring Boot 4.0.6
- **Language**: Java 21
- **Database**: PostgreSQL
- **Security**: Spring Security + JWT (JSON Web Tokens)
- **Password Encoding**: BCrypt
- **ORM**: JPA/Hibernate
- **Build Tool**: Maven

### Frontend
- **Framework**: Flutter
- **Language**: Dart
- **State Management**: StatefulWidget
- **HTTP Client**: http package
- **Local Storage**: SharedPreferences
- **Material Design**: Flutter Material package

## Project Structure

```
DailyRoutineApp/
├── dailyroutine_Backend/          # Spring Boot Backend
│   ├── src/main/java/...
│   │   ├── controller/            # REST API controllers
│   │   ├── entity/                # JPA entities
│   │   ├── service/               # Business logic
│   │   ├── repository/            # Data access layer
│   │   ├── security/              # JWT & Security config
│   │   └── dto/                   # Data transfer objects
│   ├── src/main/resources/
│   │   └── application.properties  # Database & server config
│   └── pom.xml                    # Maven dependencies
│
└── dailyroutine_Frontend/         # Flutter Frontend
    ├── lib/
    │   ├── main.dart              # App entry point
    │   ├── screens/               # UI screens
    │   │   ├── login_screen.dart
    │   │   ├── register_screen.dart
    │   │   ├── dashboard_screen.dart
    │   │   ├── profile_screen.dart
    │   │   └── add_edit_task_sheet.dart
    │   ├── services/
    │   │   └── api_service.dart   # API communication
    │   └── models/
    │       └── task_model.dart    # Data models
    ├── pubspec.yaml               # Flutter dependencies
    └── android/ios/               # Platform configs
```

## Prerequisites

### Backend
- Java 21 or higher
- Maven 3.6+
- PostgreSQL 12 or higher
- Spring Boot 4.0.6

### Frontend
- Flutter SDK 3.0+
- Dart SDK (included with Flutter)
- Android Studio or Xcode (for emulator)

## Installation & Setup

### Backend Setup

1. **Install PostgreSQL** (if not already installed)
   ```bash
   # Windows (using Chocolatey):
   choco install postgresql
   
   # macOS (using Homebrew):
   brew install postgresql
   
   # Linux (Ubuntu/Debian):
   sudo apt-get install postgresql postgresql-contrib
   ```

2. **Create Database**
   ```bash
   # Connect to PostgreSQL
   psql -U postgres
   
   # Create database
   CREATE DATABASE dailyroutine;
   
   # Exit
   \q
   ```

3. **Configure Backend**
   - Navigate to backend directory: `cd dailyroutine_Backend`
   - Update `src/main/resources/application.properties`:
     ```properties
     spring.datasource.url=jdbc:postgresql://localhost:5432/dailyroutine
     spring.datasource.username=postgres
     spring.datasource.password=YOUR_PASSWORD
     server.port=8080
     ```

4. **Build & Run Backend**
   ```bash
   cd dailyroutine_Backend
   mvn clean install
   mvn spring-boot:run
   ```
   Backend will start on `http://localhost:8080`

### Frontend Setup

1. **Install Flutter**
   ```bash
   # Download from: https://flutter.dev/docs/get-started/install
   flutter --version
   ```

2. **Navigate to Frontend**
   ```bash
   cd dailyroutine_Frontend
   flutter pub get
   ```

3. **Update API Base URL** (if needed)
   - Edit `lib/services/api_service.dart`
   - Update `baseUrl` to match your backend:
     ```dart
     static const String baseUrl = "http://10.0.2.2:8080"; // For Android Emulator
     // For physical device or iOS:
     // static const String baseUrl = "http://YOUR_IP:8080";
     ```

4. **Run Frontend**
   ```bash
   # For Android Emulator
   flutter run
   
   # For specific device
   flutter run -d <device_id>
   ```

## API Endpoints

### Authentication
- `POST /api/auth/login` - Login user
- `POST /api/users/register` - Register new user

### Tasks
- `GET /api/tasks` - Get all user tasks
- `POST /api/tasks` - Create new task
- `PUT /api/tasks/{id}` - Update task
- `PUT /api/tasks/{id}/complete` - Mark task as completed
- `DELETE /api/tasks/{id}` - Delete task
- `GET /api/tasks/stats` - Get task statistics

### Daily Challenges
- `GET /api/challenges/today` - Get today's challenge
- `PUT /api/challenges/{id}/complete` - Complete challenge

### Streaks
- `GET /api/streak` - Get user's current and longest streak

### Profile
- `GET /api/users/profile` - Get user profile with statistics

## User Flow

1. **Launch App** → Login screen (or Dashboard if already logged in)
2. **Register** → Create new account (email, password, name)
3. **Login** → Authenticate with credentials
4. **Dashboard** → View tasks, daily challenge, and streaks
5. **Manage Tasks** → Create, edit, complete, or delete tasks
6. **View Profile** → Check statistics and logout

## Authentication Flow

1. User enters credentials on login screen
2. Frontend sends credentials to `/api/auth/login`
3. Backend validates credentials and returns JWT token
4. Frontend stores token in SharedPreferences
5. Token is included in `Authorization: Bearer <token>` header for subsequent requests
6. Backend's JwtFilter validates token for protected endpoints
7. Unauthorized requests return 401 response

## Key Fixes & Improvements

✅ JWT Filter properly configured and registered in SecurityConfig
✅ Task ownership validation - users can only modify their own tasks
✅ User-specific task filtering
✅ Token-based session persistence
✅ Registration screen with validation
✅ Auto-login based on stored token
✅ Error handling and user feedback

## Testing the App

### Test Credentials (after registration)
```
Email: test@example.com
Password: password123
```

### Basic Test Flow
1. Launch app → Register new account
2. Login with credentials
3. Create a few tasks
4. Mark tasks as completed
5. View statistics in profile
6. Logout and re-login to verify token persistence

## Database Schema

### Users Table
```sql
CREATE TABLE users (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(255),
  email VARCHAR(255) UNIQUE,
  password VARCHAR(255)
);
```

### Tasks Table
```sql
CREATE TABLE tasks (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT REFERENCES users(id),
  title VARCHAR(255),
  description TEXT,
  completed BOOLEAN DEFAULT FALSE
);
```

### Streaks Table
```sql
CREATE TABLE streaks (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT REFERENCES users(id),
  current_streak INT DEFAULT 0,
  longest_streak INT DEFAULT 0
);
```

### Daily Challenges Table
```sql
CREATE TABLE daily_challenges (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  title VARCHAR(255),
  description TEXT
);
```

### User Daily Challenges Table
```sql
CREATE TABLE user_daily_challenges (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT REFERENCES users(id),
  challenge_id BIGINT REFERENCES daily_challenges(id),
  completed BOOLEAN DEFAULT FALSE,
  date DATE
);
```

## Troubleshooting

### Backend Issues

**Database Connection Failed**
- Ensure PostgreSQL is running
- Check database credentials in `application.properties`
- Verify database exists: `psql -U postgres -l`

**Port Already in Use**
- Change port in `application.properties`: `server.port=8081`

**JWT Token Invalid**
- Ensure token is properly formatted: `Bearer <token>`
- Check token expiration (default: 1 hour)

### Frontend Issues

**Cannot Connect to Backend**
- Verify backend is running on correct port
- For Android emulator: use `10.0.2.2:8080` instead of `localhost:8080`
- For physical device: use your machine's IP address
- Check firewall settings

**SharedPreferences Errors**
- Clear app cache: `flutter clean`
- Uninstall app and reinstall

**Build Errors**
- Run `flutter pub get` again
- Update Flutter: `flutter upgrade`

## Contributing

1. Fork the repository
2. Create feature branch: `git checkout -b feature/your-feature`
3. Commit changes: `git commit -m "Add feature"`
4. Push to branch: `git push origin feature/your-feature`
5. Open pull request

## Future Enhancements

- [ ] Push notifications for daily challenges
- [ ] Social features (share streaks, challenges)
- [ ] Advanced analytics and progress charts
- [ ] Dark mode support
- [ ] Offline-first sync
- [ ] Multiple languages support
- [ ] Custom challenge creation
- [ ] Team/group challenges

## License

This project is open source and available under the MIT License.

## Support

For issues or questions, please create an issue on GitHub.

## Authors

- Karthick (Backend & Frontend)

---

**Happy Routine Building! 🎯**
