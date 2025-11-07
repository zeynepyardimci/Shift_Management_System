Feature: Assignments Management
  As a system administrator
  I want to manage assignments
  So that I can assign users to shifts

  Background:
    Given I am on the API base URL
    And there is a role with name "Employee"
    And there is a location with name "Main Office"
    And there is a user with name "Test User"
    And there is a shift with start_time "2025-11-20T09:00:00Z"

  Scenario: List all assignments
    When I send a GET request to "/api/assignments"
    Then the response status should be 200
    And the response should contain an array of assignments

  Scenario: Create a new assignment
    Given the user id is stored as "userId"
    And the shift id is stored as "shiftId"
    When I send a POST request to "/api/assignments" with body:
      """
      {
        "assignment": {
          "user_id": 1,
          "shift_id": 1,
          "status": "scheduled"
        }
      }
      """
    Then the response status should be 201
    And the response should contain an assignment with status "scheduled"
    And the assignment should have an id
    And the response should include user information
    And the response should include shift information

  Scenario: Get a specific assignment
    Given there is an assignment with status "scheduled"
    When I send a GET request to "/api/assignments/{int}"
    Then the response status should be 200
    And the response should contain an assignment
    And the response should include user information
    And the response should include shift information

  Scenario: Update an assignment
    Given there is an assignment with status "scheduled"
    When I send a PATCH request to "/api/assignments/{int}" with body:
      """
      {
        "assignment": {
          "status": "completed"
        }
      }
      """
    Then the response status should be 200
    And the response should contain an assignment with status "completed"

  Scenario: Delete an assignment
    Given there is an assignment with status "scheduled"
    When I send a DELETE request to "/api/assignments/{int}"
    Then the response status should be 204
    When I send a GET request to "/api/assignments/{int}"
    Then the response status should be 404

