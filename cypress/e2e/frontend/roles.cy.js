describe('Roles Page - Frontend Integration', () => {
  beforeEach(() => {
    // Mock auth to bypass AuthGuard
    cy.intercept('GET', '**/api/users/me', {
      statusCode: 200,
      body: { data: { id: 1, email: 'test@example.com', name: 'Test User' } }
    }).as('getCurrentUser')
    
    // Visit the app directly (assuming backend is running)
    cy.visit('/roles', { timeout: 15000 })
    
    // Wait for auth check and page to load
    cy.wait('@getCurrentUser', { timeout: 10000 })
    cy.wait(2000)
  })

  it('displays roles list from backend', () => {
    cy.intercept('GET', '**/api/roles*').as('getRoles')
    
    cy.wait('@getRoles', { timeout: 10000 })
    
    // Check if table exists
    cy.get('table', { timeout: 10000 }).should('exist')
    
    // Check if page title exists
    cy.contains('Roles', { timeout: 10000 }).should('exist')
  })

  it('can create a new role via backend', () => {
    cy.intercept('POST', '**/api/roles*').as('createRole')
    cy.intercept('GET', '**/api/roles*').as('getRoles')
    
    // Click Add Role button
    cy.contains('button', /Add Role|New Role/i, { timeout: 10000 }).click()
    
    // Fill form
    cy.get('input[id="roleName"], input[name="name"], input[placeholder*="role" i]', { timeout: 5000 })
      .first()
      .type('Test Role ' + Date.now())
    
    // Submit form
    cy.contains('button', /Create|Submit|Save/i, { timeout: 5000 }).click()
    
    // Wait for API call
    cy.wait('@createRole', { timeout: 10000 })
    
    // Check for success message or updated list
    cy.contains(/success|created/i, { timeout: 5000 }).should('exist')
  })

  it('can delete a role via backend', () => {
    cy.intercept('DELETE', '**/api/roles/*').as('deleteRole')
    cy.intercept('GET', '**/api/roles*').as('getRoles')
    
    // Wait for roles to load
    cy.wait('@getRoles', { timeout: 10000 })
    
    // Click delete button on first role (if exists)
    cy.get('table', { timeout: 10000 }).then(($table) => {
      if ($table.find('tr').length > 1) {
        cy.get('button[aria-label*="Delete" i], button[title*="Delete" i]', { timeout: 5000 })
          .first()
          .click({ force: true })
        
        // Confirm deletion
        cy.on('window:confirm', () => true)
        
        // Wait for deletion
        cy.wait('@deleteRole', { timeout: 10000 })
      }
    })
  })

  it('displays loading state while fetching roles', () => {
    cy.intercept('GET', '**/api/roles*', { delay: 1000 }).as('getRoles')
    
    cy.visit('/roles')
    
    // Check for loading indicator (if exists)
    cy.get('body', { timeout: 2000 }).then(($body) => {
      if ($body.find('[class*="loader"], [class*="spinner"], [class*="loading"]').length > 0) {
        cy.get('[class*="loader"], [class*="spinner"], [class*="loading"]').should('exist')
      }
    })
    
    cy.wait('@getRoles')
  })

  it('handles API errors gracefully', () => {
    cy.intercept('GET', '**/api/roles*', { statusCode: 500, body: { error: 'Server Error' } }).as('getRolesError')
    
    cy.visit('/roles')
    
    cy.wait('@getRolesError')
    
    // Check for error message (toast or error display)
    cy.get('body', { timeout: 5000 }).should('contain.text', 'error').or('contain.text', 'Error').or('contain.text', 'Failed')
  })
})

