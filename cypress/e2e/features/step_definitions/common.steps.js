const { Given, When, Then } = require('@badeball/cypress-cucumber-preprocessor')

// Background steps
Given('I am on the API base URL', () => {
  // Store base URL for API requests
  cy.wrap('http://localhost:3000').as('apiBaseUrl')
})

// HTTP Request steps
When('I send a GET request to {string}', (url) => {
  cy.get('@apiBaseUrl').then((baseUrl) => {
    // Replace {int} with stored ID if present
    const storedId = Cypress.env('lastCreatedId')
    if (storedId && url.includes('{int}')) {
      url = url.replace(/\{int\}/g, storedId)
    }
    
    cy.request({
      method: 'GET',
      url: `${baseUrl}${url}`,
      failOnStatusCode: false,
    }).as('lastResponse')
  })
})

When('I send a POST request to {string} with body:', (url, body) => {
  cy.get('@apiBaseUrl').then((baseUrl) => {
    // Get stored IDs from environment or use defaults
    const roleId = Cypress.env('storedRoleId') || 1
    const locationId = Cypress.env('storedLocationId') || 1
    const userId = Cypress.env('storedUserId') || 1
    const shiftId = Cypress.env('storedShiftId') || 1
    
    // Replace placeholders in body
    const bodyObj = JSON.parse(body)
    
    // Replace role_id if it exists and is 1 (placeholder)
    if (bodyObj.user && bodyObj.user.role_id === 1) {
      bodyObj.user.role_id = roleId
    }
    if (bodyObj.shift && bodyObj.shift.location_id === 1) {
      bodyObj.shift.location_id = locationId
    }
    if (bodyObj.assignment) {
      if (bodyObj.assignment.user_id === 1) {
        bodyObj.assignment.user_id = userId
      }
      if (bodyObj.assignment.shift_id === 1) {
        bodyObj.assignment.shift_id = shiftId
      }
    }
    
    cy.request({
      method: 'POST',
      url: `${baseUrl}${url}`,
      body: bodyObj,
      failOnStatusCode: false,
    }).as('lastResponse')
  })
})

When('I send a PATCH request to {string} with body:', (url, body) => {
  cy.get('@apiBaseUrl').then((baseUrl) => {
    const storedId = Cypress.env('lastCreatedId')
    if (storedId && url.includes('{int}')) {
      url = url.replace(/\{int\}/g, storedId)
    }
    
    const bodyObj = JSON.parse(body)
    
    cy.request({
      method: 'PATCH',
      url: `${baseUrl}${url}`,
      body: bodyObj,
      failOnStatusCode: false,
    }).as('lastResponse')
  })
})

When('I send a DELETE request to {string}', (url) => {
  cy.get('@apiBaseUrl').then((baseUrl) => {
    const storedId = Cypress.env('lastCreatedId')
    if (storedId && url.includes('{int}')) {
      url = url.replace(/\{int\}/g, storedId)
    }
    
    cy.request({
      method: 'DELETE',
      url: `${baseUrl}${url}`,
      failOnStatusCode: false,
    }).as('lastResponse')
  })
})

// Response validation steps
Then('the response status should be {int}', (statusCode) => {
  cy.get('@lastResponse').its('status').should('eq', statusCode)
})

Then('the response should contain an array of {string}', (entityType) => {
  cy.get('@lastResponse').its('body').should('be.an', 'array')
})

Then('the response should contain an array of roles', () => {
  cy.get('@lastResponse').its('body').should('be.an', 'array')
})

Then('the response should contain an array of locations', () => {
  cy.get('@lastResponse').its('body').should('be.an', 'array')
})

Then('the response should contain an array of users', () => {
  cy.get('@lastResponse').its('body').should('be.an', 'array')
})

Then('the response should contain an array of shifts', () => {
  cy.get('@lastResponse').its('body').should('be.an', 'array')
})

Then('the response should contain an array of assignments', () => {
  cy.get('@lastResponse').its('body').should('be.an', 'array')
})

Then('the response should contain a {string} with name {string}', (entityType, name) => {
  cy.get('@lastResponse').its('body.name').should('eq', name)
})

Then('the response should contain a {string} with email {string}', (entityType, email) => {
  cy.get('@lastResponse').its('body.email').should('eq', email)
})

Then('the response should contain a {string} with address {string}', (entityType, address) => {
  cy.get('@lastResponse').its('body.address').should('eq', address)
})

Then('the response should contain a {string} with start_time {string}', (entityType, startTime) => {
  cy.get('@lastResponse').its('body.start_time').should('include', startTime.split('T')[0])
})

Then('the response should contain a {string} with end_time {string}', (entityType, endTime) => {
  cy.get('@lastResponse').its('body.end_time').should('include', endTime.split('T')[0])
})

Then('the response should contain an {string} with status {string}', (entityType, status) => {
  cy.get('@lastResponse').its('body.status').should('eq', status)
})

Then('the {string} should have an id', (entityType) => {
  cy.get('@lastResponse').its('body.id').should('exist').and('be.a', 'number')
  cy.get('@lastResponse').then((response) => {
    Cypress.env('lastCreatedId', response.body.id)
  })
})

Then('the location should have an address {string}', (address) => {
  cy.get('@lastResponse').its('body.address').should('eq', address)
})

Then('the response should include role information', () => {
  cy.get('@lastResponse').its('body.role').should('exist')
})

Then('the response should include location information', () => {
  cy.get('@lastResponse').its('body.location').should('exist')
})

Then('the response should include user information', () => {
  cy.get('@lastResponse').its('body.user').should('exist')
})

Then('the response should include shift information', () => {
  cy.get('@lastResponse').its('body.shift').should('exist')
})

Then('the response should contain a role', () => {
  cy.get('@lastResponse').its('body').should('exist')
  cy.get('@lastResponse').its('body.name').should('exist')
})

Then('the response should contain a location', () => {
  cy.get('@lastResponse').its('body').should('exist')
  cy.get('@lastResponse').its('body.name').should('exist')
})

Then('the response should contain a user', () => {
  cy.get('@lastResponse').its('body').should('exist')
  cy.get('@lastResponse').its('body.name').should('exist')
})

Then('the response should contain a shift', () => {
  cy.get('@lastResponse').its('body').should('exist')
  cy.get('@lastResponse').its('body.start_time').should('exist')
})

Then('the response should contain an assignment', () => {
  cy.get('@lastResponse').its('body').should('exist')
  cy.get('@lastResponse').its('body.user_id').should('exist')
})

