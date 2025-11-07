describe('Assignments Page - Frontend Integration', () => {
  beforeEach(() => {
    // Mock auth to bypass AuthGuard
    cy.intercept('GET', '**/api/users/me', {
      statusCode: 200,
      body: { data: { id: 1, email: 'test@example.com', name: 'Test User' } }
    }).as('getCurrentUser')
    
    // Visit the app directly
    cy.visit('/assignments', { timeout: 15000 })
    cy.wait('@getCurrentUser', { timeout: 10000 })
    cy.wait(2000)
  })

  it('displays assignments list from backend', () => {
    cy.intercept('GET', '**/api/assignments*').as('getAssignments')
    cy.intercept('GET', '**/api/users*').as('getUsers')
    cy.intercept('GET', '**/api/shifts*').as('getShifts')
    
    cy.wait('@getAssignments', { timeout: 10000 })
    cy.wait('@getUsers', { timeout: 10000 })
    cy.wait('@getShifts', { timeout: 10000 })
    
    cy.get('table, [class*="table"], [class*="list"]', { timeout: 10000 }).should('exist')
    cy.contains('Assignments', { timeout: 10000 }).should('exist')
  })

  it('can create new assignment via backend', () => {
    cy.intercept('POST', '**/api/assignments*').as('createAssignment')
    cy.intercept('GET', '**/api/assignments*').as('getAssignments')
    cy.intercept('GET', '**/api/users*').as('getUsers')
    cy.intercept('GET', '**/api/shifts*').as('getShifts')
    
    cy.wait('@getUsers', { timeout: 10000 })
    cy.wait('@getShifts', { timeout: 10000 })
    
    cy.contains('button', /Add Assignment|New Assignment/i, { timeout: 10000 }).click()
    
    // Select user and shift if dropdowns exist
    cy.get('body', { timeout: 5000 }).then(($body) => {
      const selects = $body.find('select, [role="combobox"]')
      if (selects.length >= 2) {
        cy.get('select, [role="combobox"]').first().click({ force: true })
        cy.get('[role="option"]').first().click({ force: true })
        
        cy.get('select, [role="combobox"]').eq(1).click({ force: true })
        cy.get('[role="option"]').first().click({ force: true })
      }
    })
    
    cy.contains('button', /Create|Submit|Save/i, { timeout: 5000 }).click()
    
    cy.wait('@createAssignment', { timeout: 10000 })
    cy.contains(/success|created/i, { timeout: 5000 }).should('exist')
  })

  it('can update assignment status via backend', () => {
    cy.intercept('PATCH', '**/api/assignments/*').as('updateAssignment')
    cy.intercept('GET', '**/api/assignments*').as('getAssignments')
    
    cy.wait('@getAssignments', { timeout: 10000 })
    
    // Look for status buttons or dropdowns
    cy.get('body', { timeout: 10000 }).then(($body) => {
      const statusButtons = $body.find('button:contains("Accept"), button:contains("Reject"), button:contains("Complete")')
      if (statusButtons.length > 0) {
        cy.wrap(statusButtons.first()).click({ force: true })
        cy.wait('@updateAssignment', { timeout: 10000 })
      }
    })
  })
})

