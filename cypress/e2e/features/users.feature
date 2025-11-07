Feature: Users Management
  As a system administrator
  I want to manage users
  So that I can assign them to shifts and roles

  Background:
    Given I am on the API base URL
    And there is a role with name "Employee"

  Scenario: List all users
    When I send a GET request to "/api/users"
    Then the response status should be 200
    And the response should contain an array of users

  Scenario: Create a new user
    Given the role id is stored as "roleId"
    When I send a POST request to "/api/users" with body:
      """
      {
        "user": {
          "name": "John Doe",
          "email": "john.doe@example.com",
          "role_id": 1
        }
      }
      """
    Then the response status should be 201
    And the response should contain a user with name "John Doe"
    And the response should contain a user with email "john.doe@example.com"
    And the user should have an id

  Scenario: Get a specific user
    Given there is a user with name "Jane Smith"
    When I send a GET request to "/api/users/{int}"
    Then the response status should be 200
    And the response should contain a user with name "Jane Smith"
    And the response should include role information

  Scenario: Update a user
    Given there is a user with name "Bob Johnson"
    When I send a PATCH request to "/api/users/{int}" with body:
      """
      {
        "user": {
          "name": "Robert Johnson",
          "email": "robert.johnson@example.com"
        }
      }
      """
    Then the response status should be 200
    And the response should contain a user with name "Robert Johnson"

  Scenario: Delete a user
    Given there is a user with name "Temp User"
    When I send a DELETE request to "/api/users/{int}"
    Then the response status should be 204
    When I send a GET request to "/api/users/{int}"
    Then the response status should be 404

