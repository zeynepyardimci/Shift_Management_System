describe('Navigation and Layout', () => {
  beforeEach(() => {
    cy.request('POST', '/api/login', {
      email: 'test@example.com',
      password: 'password123'
    })
    cy.visit('/')
  })

  it('shows main navigation menu', () => {
    cy.get('[data-testid=main-nav]').should('exist')
    cy.get('[data-testid=nav-dashboard]').should('exist')
    cy.get('[data-testid=nav-shifts]').should('exist')
    cy.get('[data-testid=nav-users]').should('exist')
    cy.get('[data-testid=nav-locations]').should('exist')
    cy.get('[data-testid=nav-assignments]').should('exist')
  })

  it('can navigate between pages', () => {
    cy.get('[data-testid=nav-shifts]').click()
    cy.url().should('include', '/shifts')
    
    cy.get('[data-testid=nav-users]').click()
    cy.url().should('include', '/users')
    
    cy.get('[data-testid=nav-locations]').click()
    cy.url().should('include', '/locations')
  })

  it('shows user menu', () => {
    cy.get('[data-testid=user-menu]').click()
    cy.get('[data-testid=logout-button]').should('exist')
  })

  it('can logout', () => {
    cy.get('[data-testid=user-menu]').click()
    cy.get('[data-testid=logout-button]').click()
    cy.url().should('include', '/login')
  })
})