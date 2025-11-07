describe('Authentication', () => {
  beforeEach(() => {
    cy.visit('/login')
  })

  it('shows login form', () => {
    cy.get('input[name=email]').should('exist')
    cy.get('input[name=password]').should('exist')
    cy.get('button[type=submit]').should('exist')
  })

  it('can login with correct credentials', () => {
    cy.get('input[name=email]').type('test@example.com')
    cy.get('input[name=password]').type('password123')
    cy.get('button[type=submit]').click()

    // Should redirect to dashboard after login
    cy.url().should('include', '/')
    cy.get('[data-testid=user-menu]').should('exist')
  })

  it('shows error with incorrect credentials', () => {
    cy.get('input[name=email]').type('wrong@example.com')
    cy.get('input[name=password]').type('wrongpass')
    cy.get('button[type=submit]').click()

    cy.get('[data-testid=error-message]').should('exist')
    cy.url().should('include', '/login')
  })
})