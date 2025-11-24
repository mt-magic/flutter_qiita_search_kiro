# Property Test: Search Query API Transmission

## Overview
This property test validates **Property 1** from the design document, which states:
> For any non-empty search query, when a search is executed, a request containing that search query must be sent to the Qiita API.

**Validates: 要件 1.1**

## Test File
`search_query_api_property_test.dart`

## What This Test Validates

### Test 1: Basic Search Query Transmission (100 iterations)
For each iteration:
1. Generates a random non-empty search query (1-5 words)
2. Executes the search using `QiitaApiClient.searchArticles(query)`
3. Verifies that:
   - The API is called exactly once
   - The request uses HTTPS protocol
   - The request is sent to `qiita.com`
   - The endpoint is `/api/v2/items`
   - The `query` parameter matches the search query
   - Default pagination parameters (`page`, `per_page`) are included

### Test 2: Custom Pagination Parameters (100 iterations)
For each iteration:
1. Generates random search parameters (query, page, perPage)
2. Executes the search with custom pagination
3. Verifies that:
   - All parameters are correctly transmitted to the API
   - The `query`, `page`, and `per_page` parameters match the input values

## Running the Test

### Option 1: Run specific test file
```bash
flutter test test/services/search_query_api_property_test.dart
```

### Option 2: Use the provided batch script
```bash
run_property_test.bat
```

### Option 3: Run all tests
```bash
flutter test
```

## Expected Behavior
- All 100 iterations should pass for both test cases
- The test validates that the API client correctly constructs and sends requests with the proper query parameters
- Any failure indicates that the search query is not being properly transmitted to the Qiita API

## Implementation Details
- Uses `mockito` to mock HTTP client
- Uses `faker` to generate random test data
- Each test runs 100 iterations to ensure property holds across diverse inputs
- Tests verify both the structure of the API request and the correctness of query parameters
