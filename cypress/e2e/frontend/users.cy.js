describe('Users Page - Frontend Integration', () => {
  beforeEach(() => {
    // Mock auth to bypass AuthGuard
    cy.intercept('GET', '**/api/users/me', {
      statusCode: 200,
      body: { data: { id: 1, email: 'test@example.com', name: 'Test User' } }
    }).as('getCurrentUser')
    
    // Visit the app directly
    cy.visit('/users', { timeout: 15000 })
    cy.wait('@getCurrentUser', { timeout: 10000 })
    cy.wait(2000)
  })

  it('displays users list from backend', () => {
    cy.intercept('GET', '**/api/users*').as('getUsers')
    cy.intercept('GET', '**/api/roles*').as('getRoles')
    
    cy.wait('@getUsers', { timeout: 10000 })
    cy.wait('@getRoles', { timeout: 10000 })
    
    cy.get('table', { timeout: 10000 }).should('exist')
    cy.contains('Users', { timeout: 10000 }).should('exist')
  })

  it('can create new user via backend', () => {
    cy.intercept('POST', '**/api/users*').as('createUser')
    cy.intercept('GET', '**/api/users*').as('getUsers')
    cy.intercept('GET', '**/api/roles*').as('getRoles')
    
    // Wait for roles to load first
    cy.wait('@getRoles', { timeout: 10000 })
    
    // Click Add User button
    cy.contains('button', /Add User|New User/i, { timeout: 10000 }).click()
    
    // Fill form
    const testName = 'Test User ' + Date.now()
    const testEmail = 'test' + Date.now() + '@example.com'
    
    cy.get('input[name="name"], input[id*="name" i]', { timeout: 5000 })
      .first()
      .type(testName)
    
    cy.get('input[name="email"], input[type="email"]', { timeout: 5000 })
      .first()
      .type(testEmail)
    
    // Select first role if dropdown exists
    cy.get('body', { timeout: 5000 }).then(($body) => {
      if ($body.find('select, [role="combobox"]').length > 0) {
        cy.get('select, [role="combobox"]').first().click({ force: true })
        cy.get('[role="option"]').first().click({ force: true })
      }
    })
    
    // Submit
    cy.contains('button', /Create|Submit|Save/i, { timeout: 5000 }).click()
    
    cy.wait('@createUser', { timeout: 10000 })
    cy.contains(/success|created/i, { timeout: 5000 }).should('exist')
  })

  it('can delete user via backend', () => {
    cy.intercept('DELETE', '**/api/users/*').as('deleteUser')
    cy.intercept('GET', '**/api/users*').as('getUsers')
    
    cy.wait('@getUsers', { timeout: 10000 })
    
    cy.get('table', { timeout: 10000 }).then(($table) => {
      if ($table.find('tr').length > 1) {
        cy.get('button[aria-label*="Delete" i], button[title*="Delete" i]', { timeout: 5000 })
          .first()
          .click({ force: true })
        
        cy.on('window:confirm', () => true)
        cy.wait('@deleteUser', { timeout: 10000 })
      }
    })
  })
})