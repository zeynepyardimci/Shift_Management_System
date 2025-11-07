describe('Shifts Page - Frontend Integration', () => {
  beforeEach(() => {
    // Mock auth to bypass AuthGuard
    cy.intercept('GET', '**/api/users/me', {
      statusCode: 200,
      body: { data: { id: 1, email: 'test@example.com', name: 'Test User' } }
    }).as('getCurrentUser')
    
    // Visit the app directly
    cy.visit('/shifts', { timeout: 15000 })
    cy.wait('@getCurrentUser', { timeout: 10000 })
    cy.wait(2000)
  })

  it('displays shifts list from backend', () => {
    cy.intercept('GET', '**/api/shifts*').as('getShifts')
    cy.intercept('GET', '**/api/locations*').as('getLocations')
    
    cy.wait('@getShifts', { timeout: 10000 })
    cy.wait('@getLocations', { timeout: 10000 })
    
    cy.get('table', { timeout: 10000 }).should('exist')
    cy.contains('Shifts', { timeout: 10000 }).should('exist')
  })

  it('can create new shift via backend', () => {
    cy.intercept('POST', '**/api/shifts*').as('createShift')
    cy.intercept('GET', '**/api/shifts*').as('getShifts')
    cy.intercept('GET', '**/api/locations*').as('getLocations')
    
    cy.wait('@getLocations', { timeout: 10000 })
    
    cy.contains('button', /Add Shift|New Shift/i, { timeout: 10000 }).click()
    
    // Fill shift form
    const tomorrow = new Date()
    tomorrow.setDate(tomorrow.getDate() + 1)
    const dateStr = tomorrow.toISOString().split('T')[0]
    const startTime = '09:00'
    const endTime = '17:00'
    
    // Try to fill date and time fields
    cy.get('body', { timeout: 5000 }).then(($body) => {
      if ($body.find('input[type="date"]').length > 0) {
        cy.get('input[type="date"]').first().type(dateStr, { force: true })
      }
      if ($body.find('input[type="time"]').length > 0) {
        cy.get('input[type="time"]').first().type(startTime, { force: true })
        cy.get('input[type="time"]').eq(1).type(endTime, { force: true })
      }
    })
    
    // Select location if dropdown exists
    cy.get('body', { timeout: 5000 }).then(($body) => {
      if ($body.find('select, [role="combobox"]').length > 0) {
        cy.get('select, [role="combobox"]').first().click({ force: true })
        cy.get('[role="option"]').first().click({ force: true })
      }
    })
    
    cy.contains('button', /Create|Submit|Save/i, { timeout: 5000 }).click()
    
    cy.wait('@createShift', { timeout: 10000 })
    cy.contains(/success|created/i, { timeout: 5000 }).should('exist')
  })

  it('can delete shift via backend', () => {
    cy.intercept('DELETE', '**/api/shifts/*').as('deleteShift')
    cy.intercept('GET', '**/api/shifts*').as('getShifts')
    
    cy.wait('@getShifts', { timeout: 10000 })
    
    cy.get('table', { timeout: 10000 }).then(($table) => {
      if ($table.find('tr').length > 1) {
        cy.get('button[aria-label*="Delete" i], button[title*="Delete" i]', { timeout: 5000 })
          .first()
          .click({ force: true })
        
        cy.on('window:confirm', () => true)
        cy.wait('@deleteShift', { timeout: 10000 })
      }
    })
  })
})