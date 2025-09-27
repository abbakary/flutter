# Hybrid AI + Manual Car Diagnosis Tool

A comprehensive car diagnosis system that combines AI-powered image analysis with manual symptom input to identify vehicle issues and generate detailed reports with cost estimates.

## Features

### 🔧 Core Functionality
- **Manual Input**: Upload images and describe symptoms
- **AI Analysis**: Intelligent part identification and issue detection
- **Hybrid Reasoning**: Combines visual and textual data for accurate diagnosis
- **Cost Estimation**: Provides repair cost ranges and time estimates
- **Priority Assessment**: Categorizes issues by urgency level
- **Detailed Reports**: Management-friendly diagnostic reports

### 📱 Mobile App Features
- Clean, intuitive Flutter interface
- Camera integration for image capture
- Gallery image selection
- Real-time diagnosis processing
- Comprehensive report generation
- Vehicle management system

### 🚀 Backend Features
- Django REST API
- SQLite database (easily upgradeable to PostgreSQL)
- AI diagnosis engine
- Image upload handling
- Report generation system

## Project Structure

```
flutterpro/
├── myapp/                          # Flutter mobile app
│   ├── lib/
│   │   ├── models/                 # Data models
│   │   ├── providers/              # State management
│   │   ├── screens/                # UI screens
│   │   ├── services/               # API services
│   │   └── main.dart
│   └── pubspec.yaml
├── car_diagnosis_backend/          # Django backend
│   ├── diagnosis/                  # Main app
│   │   ├── models.py              # Database models
│   │   ├── views.py               # API endpoints
│   │   ├── serializers.py         # Data serialization
│   │   └── ai_engine.py           # AI diagnosis logic
│   ├── manage.py
│   └── requirements.txt
└── README.md
```

## Setup Instructions

### Backend Setup (Django)

1. **Navigate to backend directory:**
   ```bash
   cd car_diagnosis_backend
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Run migrations:**
   ```bash
   python manage.py makemigrations
   python manage.py migrate
   ```

4. **Create sample data:**
   ```bash
   python create_sample_data.py
   ```

5. **Start the server:**
   ```bash
   python manage.py runserver
   ```

   The API will be available at `http://127.0.0.1:8000/api/`

### Frontend Setup (Flutter)

1. **Navigate to Flutter app directory:**
   ```bash
   cd myapp
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

## API Endpoints

### Vehicles
- `GET /api/vehicles/` - List all vehicles
- `POST /api/vehicles/` - Create new vehicle

### Diagnosis Sessions
- `GET /api/diagnosis-sessions/` - List diagnosis sessions
- `POST /api/diagnosis-sessions/` - Create new diagnosis session
- `POST /api/diagnosis-sessions/{id}/upload_image/` - Upload image
- `POST /api/diagnosis-sessions/{id}/run_diagnosis/` - Run AI diagnosis
- `GET /api/diagnosis-sessions/{id}/generate_report/` - Generate report

## Usage Flow

1. **Vehicle Selection**: Choose existing vehicle or add new one
2. **Symptom Input**: Describe issues and upload relevant images
3. **AI Analysis**: System processes symptoms and images
4. **Report Generation**: Detailed diagnosis with cost estimates
5. **Action Planning**: Review suggested repairs and priorities

## Key Models

### Vehicle
- Make, model, year, mileage
- VIN (optional)
- Creation timestamp

### Diagnosis Session
- Vehicle reference
- Symptom description
- Recent issues
- Priority level
- Associated images

### Diagnosis Result
- Identified parts
- Detected issues
- Suggested actions
- Cost estimates (min/max)
- Time estimates
- Confidence score

## AI Engine Features

### Symptom Analysis
- Text processing for symptom identification
- Pattern matching with known issues
- Confidence scoring

### Part Identification
- Keyword-based part recognition
- Image analysis placeholder (ready for ML integration)
- Multi-part issue detection

### Cost Estimation
- Database-driven cost ranges
- Time estimation for repairs
- Priority-based recommendations

## Future Enhancements

### Planned Features
- **Computer Vision**: Real image analysis using TensorFlow/PyTorch
- **Machine Learning**: Improved diagnosis accuracy with training data
- **Fleet Management**: Multi-vehicle tracking and analytics
- **Maintenance Scheduling**: Automated service reminders
- **Integration**: OBD-II scanner connectivity
- **Reporting**: Advanced analytics and trends

### Technical Improvements
- **Database**: PostgreSQL for production
- **Authentication**: User management system
- **Cloud Storage**: AWS S3 for image storage
- **Push Notifications**: Real-time updates
- **Offline Mode**: Local data caching

## Technology Stack

### Backend
- **Framework**: Django 4.2 + Django REST Framework
- **Database**: SQLite (development) / PostgreSQL (production)
- **Image Processing**: Pillow
- **API**: RESTful endpoints with JSON responses

### Frontend
- **Framework**: Flutter 3.x
- **State Management**: Provider pattern
- **HTTP Client**: Dio
- **Image Handling**: image_picker
- **UI**: Material Design 3

### AI/ML (Future)
- **Computer Vision**: TensorFlow Lite / PyTorch Mobile
- **NLP**: spaCy for symptom analysis
- **ML Pipeline**: scikit-learn for pattern recognition

## Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/new-feature`)
3. Commit changes (`git commit -am 'Add new feature'`)
4. Push to branch (`git push origin feature/new-feature`)
5. Create Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review the API endpoints

---

**Note**: This is a development version. For production deployment, ensure proper security configurations, database optimization, and error handling.