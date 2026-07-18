# Architecture

## Structure

Clean Architecture with 3 layers per feature:

```
lib/
├── core/
│   ├── constants/
│   ├── errors/
│   ├── network/
│   ├── services/
│   └── utils/
├── features/
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── bloc/
│   │       ├── pages/
│   │       └── widgets/
│   ├── location/
│   ├── pharmacies/
│   └── weather/
├── config/
│   ├── routes/
│   └── theme/
└── main.dart
```

## Layers

### Presentation
- BLoC: state management
- Pages: screens
- Widgets: UI components

### Domain
- Entities: business models
- Repositories: interfaces
- UseCases: business logic

### Data
- Models: JSON mapping
- Datasources: data access (remote/local)
- Repositories: implement interfaces

## Data Flow

User action -> BLoC event -> UseCase -> Repository -> DataSource -> API/DB

Result flows back: DataSource -> Repository -> BLoC -> State -> UI update

## Key Abstractions

Repositories define contracts at domain level. Data layer implements them.
UseCases handle business logic and return Either<Failure, Success>.
BLoCs listen to UseCases and emit states that UI consumes.
