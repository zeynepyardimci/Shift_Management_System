Feature: Roles Management
  As a system administrator
  I want to manage roles
  So that I can assign appropriate roles to users

  Background:
    Given I am on the API base URL

  Scenario: List all roles
    When I send a GET request to "/api/roles"
    Then the response status should be 200
    And the response should contain an array of roles

  Scenario: Create a new role
    When I send a POST request to "/api/roles" with body:
      """
      {
        "role": {
          "name": "Manager"
        }
      }
      """
    Then the response status should be 201
    And the response should contain a role with name "Manager"
    And the role should have an id

  Scenario: Get a specific role
    Given there is a role with name "Admin"
    When I send a GET request to "/api/roles/{int}"
    Then the response status should be 200
    And the response should contain a role with name "Admin"

  Scenario: Update a role
    Given there is a role with name "Employee"
    When I send a PATCH request to "/api/roles/{int}" with body:
      """
      {
        "role": {
          "name": "Senior Employee"
        }
      }
      """
    Then the response status should be 200
    And the response should contain a role with name "Senior Employee"

  Scenario: Delete a role
    Given there is a role with name "Temporary"
    When I send a DELETE request to "/api/roles/{int}"
    Then the response status should be 204
    When I send a GET request to "/api/roles/{int}"
    Then the response status should be 404

