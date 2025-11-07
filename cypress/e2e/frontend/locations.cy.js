describe('Locations Page - Frontend Integration', () => {
  beforeEach(() => {
    // Mock auth to bypass AuthGuard
    cy.intercept('GET', '**/api/users/me', {
      statusCode: 200,
      body: { data: { id: 1, email: 'test@example.com', name: 'Test User' } }
    }).as('getCurrentUser')
    
    // Visit the app directly
    cy.visit('/locations', { timeout: 15000 })
    cy.wait('@getCurrentUser', { timeout: 10000 })
    cy.wait(2000)
  })

  it('displays locations list from backend', () => {
    cy.intercept('GET', '**/api/locations*').as('getLocations')
    
    cy.wait('@getLocations', { timeout: 10000 })
    cy.get('table', { timeout: 10000 }).should('exist')
    cy.contains('Locations', { timeout: 10000 }).should('exist')
  })

  it('can create new location via backend', () => {
    cy.intercept('POST', '**/api/locations*').as('createLocation')
    cy.intercept('GET', '**/api/locations*').as('getLocations')
    
    cy.contains('button', /Add Location|New Location/i, { timeout: 10000 }).click()
    
    const testName = 'Test Location ' + Date.now()
    const testAddress = 'Test Address ' + Date.now()
    
    cy.get('input[name="name"], input[id*="name" i]', { timeout: 5000 })
      .first()
      .type(testName)
    
    cy.get('input[name="address"], input[id*="address" i]', { timeout: 5000 })
      .first()
      .type(testAddress)
    
    cy.contains('button', /Create|Submit|Save/i, { timeout: 5000 }).click()
    
    cy.wait('@createLocation', { timeout: 10000 })
    cy.contains(/success|created/i, { timeout: 5000 }).should('exist')
  })

  it('can delete location via backend', () => {
    cy.intercept('DELETE', '**/api/locations/*').as('deleteLocation')
    cy.intercept('GET', '**/api/locations*').as('getLocations')
    
    cy.wait('@getLocations', { timeout: 10000 })
    
    cy.get('table', { timeout: 10000 }).then(($table) => {
      if ($table.find('tr').length > 1) {
        cy.get('button[aria-label*="Delete" i], button[title*="Delete" i]', { timeout: 5000 })
          .first()
          .click({ force: true })
        
        cy.on('window:confirm', () => true)
        cy.wait('@deleteLocation', { timeout: 10000 })
      }
    })
  })
})