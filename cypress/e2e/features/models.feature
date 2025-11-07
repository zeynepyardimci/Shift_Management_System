Feature: Basic models smoke scenarios

  In order to verify the main index pages respond
  As a developer
  I want to request the five main model index routes and assert they return a non-error status

  Scenario: Roles index responds
    Given I request "/roles"
    Then the response status should be less than 400

  Scenario: Locations index responds
    Given I request "/locations"
    Then the response status should be less than 400

  Scenario: Users index responds
    Given I request "/users"
    Then the response status should be less than 400

  Scenario: Shifts index responds
    Given I request "/shifts"
    Then the response status should be less than 400

  Scenario: Assignments index responds
    Given I request "/assignments"
    Then the response status should be less than 400
