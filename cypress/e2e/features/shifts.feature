Feature: Shifts Management
  As a system administrator
  I want to manage shifts
  So that I can schedule work shifts for locations

  Background:
    Given I am on the API base URL
    And there is a location with name "Main Office"

  Scenario: List all shifts
    When I send a GET request to "/api/shifts"
    Then the response status should be 200
    And the response should contain an array of shifts

  Scenario: Create a new shift
    Given the location id is stored as "locationId"
    When I send a POST request to "/api/shifts" with body:
      """
      {
        "shift": {
          "start_time": "2025-11-15T09:00:00Z",
          "end_time": "2025-11-15T17:00:00Z",
          "location_id": 1
        }
      }
      """
    Then the response status should be 201
    And the response should contain a shift with start_time "2025-11-15T09:00:00Z"
    And the response should contain a shift with end_time "2025-11-15T17:00:00Z"
    And the shift should have an id

  Scenario: Get a specific shift
    Given there is a shift with start_time "2025-11-16T09:00:00Z"
    When I send a GET request to "/api/shifts/{int}"
    Then the response status should be 200
    And the response should contain a shift
    And the response should include location information

  Scenario: Update a shift
    Given there is a shift with start_time "2025-11-17T09:00:00Z"
    When I send a PATCH request to "/api/shifts/{int}" with body:
      """
      {
        "shift": {
          "start_time": "2025-11-17T10:00:00Z",
          "end_time": "2025-11-17T18:00:00Z"
        }
      }
      """
    Then the response status should be 200
    And the response should contain a shift with start_time "2025-11-17T10:00:00Z"

  Scenario: Delete a shift
    Given there is a shift with start_time "2025-11-18T09:00:00Z"
    When I send a DELETE request to "/api/shifts/{int}"
    Then the response status should be 204
    When I send a GET request to "/api/shifts/{int}"
    Then the response status should be 404

