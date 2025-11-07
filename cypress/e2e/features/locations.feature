Feature: Locations Management
  As a system administrator
  I want to manage locations
  So that I can assign shifts to different locations

  Background:
    Given I am on the API base URL

  Scenario: List all locations
    When I send a GET request to "/api/locations"
    Then the response status should be 200
    And the response should contain an array of locations

  Scenario: Create a new location
    When I send a POST request to "/api/locations" with body:
      """
      {
        "location": {
          "name": "Main Office",
          "address": "123 Main St, City, Country"
        }
      }
      """
    Then the response status should be 201
    And the response should contain a location with name "Main Office"
    And the location should have an address "123 Main St, City, Country"
    And the location should have an id

  Scenario: Get a specific location
    Given there is a location with name "Branch Office"
    When I send a GET request to "/api/locations/{int}"
    Then the response status should be 200
    And the response should contain a location with name "Branch Office"

  Scenario: Update a location
    Given there is a location with name "Warehouse"
    When I send a PATCH request to "/api/locations/{int}" with body:
      """
      {
        "location": {
          "name": "Main Warehouse",
          "address": "456 Industrial Blvd"
        }
      }
      """
    Then the response status should be 200
    And the response should contain a location with name "Main Warehouse"

  Scenario: Delete a location
    Given there is a location with name "Temporary Location"
    When I send a DELETE request to "/api/locations/{int}"
    Then the response status should be 204
    When I send a GET request to "/api/locations/{int}"
    Then the response status should be 404

