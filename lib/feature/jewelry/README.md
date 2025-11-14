# Jewelry Valuation Feature - Frontend Documentation

## Overview
The jewelry valuation feature provides a comprehensive UI for calculating jewelry values based on real-time Gold and Silver prices.

## File Structure

```
lib/feature/jewelry/
├── data/
│   └── services/
│       └── jewelry_api_service.dart    # API service for backend communication
├── domain/
│   └── models/
│       └── jewelry_valuation_model.dart # Data models
└── presentation/
    └── jewelry_valuation_screen.dart   # Main UI screen
```

## Components

### 1. Models (`domain/models/jewelry_valuation_model.dart`)

Data models for the jewelry valuation feature:

- **MetalPriceModel**: Represents metal price data
- **AllPricesModel**: Contains both Gold and Silver prices
- **JewelryInput**: Input data structure for valuation
- **MakingCharges**: Making charges configuration
- **ValuationBreakdown**: Breakdown of calculated values
- **JewelryValuationModel**: Complete valuation result
- **PurityOption**: Purity option with details
- **PurityOptionsResponse**: Response containing purity options

### 2. API Service (`data/services/jewelry_api_service.dart`)

Handles all API communication with the backend.

#### Methods:
- `getGoldPrice({unit, currency})` - Fetch Gold price
- `getSilverPrice({unit, currency})` - Fetch Silver price
- `getAllPrices({unit, currency})` - Fetch both prices
- `calculateValuation(JewelryInput)` - Calculate valuation
- `getPurityOptions(String metalType)` - Get purity options

#### Error Handling:
- Comprehensive error handling with user-friendly messages
- Analytics and crash reporting integration
- Network error detection and handling

### 3. UI Screen (`presentation/jewelry_valuation_screen.dart`)

Main screen for jewelry valuation with the following features:

#### Features:
- **Real-time Price Display**: Shows current Gold and Silver prices with refresh button
- **Metal Type Selection**: Toggle between Gold and Silver
- **Purity Selection**: Dropdown with available purity options (dynamically loaded)
- **Weight Input**: Text field for weight in grams
- **Price Unit Toggle**: Switch between gram and ounce
- **Optional Fields**:
  - Wastage percentage
  - Making charges (flat or per gram)
  - Additional stones value
  - Tax percentage
- **Calculate Button**: Triggers valuation calculation
- **Results Display**: 
  - Final value (highlighted)
  - Detailed breakdown
  - Stale price warnings
  - Calculation timestamp

#### UI Components:
- Material Design 3 components
- Responsive layout
- Loading states
- Error messages
- Form validation

## Navigation

The feature is accessible via:
- Route: `/jewelry-valuation`
- Dashboard: Tap on "Jewelry" card in the Investments section

## Usage Flow

1. **Load Prices**: Screen automatically loads current metal prices on init
2. **Select Metal**: Choose Gold or Silver
3. **Select Purity**: Choose from available purity options
4. **Enter Weight**: Input weight in grams
5. **Optional Fields**: Add wastage, making charges, stones value, and tax if needed
6. **Calculate**: Tap "Calculate Valuation" button
7. **View Results**: See detailed breakdown of the valuation

## Integration

### Adding to Dashboard

The feature is already integrated into the main dashboard. The "Jewelry" card in the Investments section navigates to the valuation screen.

### Route Configuration

Routes are configured in:
- `lib/route/route_names.dart` - Route name constant
- `lib/route/routes.dart` - Route definition

## API Endpoints Used

- `GET /api/v1/jewelry/prices` - Get both prices
- `GET /api/v1/jewelry/prices/gold` - Get Gold price
- `GET /api/v1/jewelry/prices/silver` - Get Silver price
- `POST /api/v1/jewelry/calculate` - Calculate valuation
- `GET /api/v1/jewelry/purity-options/:metalType` - Get purity options

## Error Handling

The UI handles various error scenarios:
- Network errors with retry options
- API errors with user-friendly messages
- Validation errors with inline feedback
- Stale data warnings

## State Management

The screen uses local state management with `StatefulWidget`:
- Form controllers for input fields
- Loading states for async operations
- Error state management
- Results state

## Future Enhancements

Potential improvements:
- Save valuation history
- Export valuation reports
- Price history charts
- Multiple jewelry items calculation
- Currency conversion
- Integration with jewelry inventory

## Testing

To test the feature:
1. Navigate to the jewelry valuation screen
2. Verify prices load correctly
3. Test with different metal types and purities
4. Test optional fields
5. Verify calculation accuracy
6. Test error scenarios (network failures, invalid inputs)

## Dependencies

No additional dependencies required. Uses existing packages:
- `dio` - HTTP client
- `intl` - Date/number formatting
- `loading_animation_widget` - Loading indicators
- `go_router` - Navigation

