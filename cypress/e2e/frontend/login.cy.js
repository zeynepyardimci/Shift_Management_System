describe('Login Page', () => {
  beforeEach(() => {
    // Stub API endpoints
    cy.intercept('POST', '/api/users/sign_in', {
      statusCode: 200,
      body: { 
        data: { 
          token: 'fake-jwt-token',
          user: { id: 1, email: 'test@example.com', role: 'admin' }
        }
      }
    }).as('loginRequest')

    cy.intercept('GET', '/api/users/me', {
      statusCode: 200,
      body: { 
        data: { 
          id: 1, 
          email: 'test@example.com', 
          role: 'admin' 
        }
      }
    })
    
    cy.visit('/login')
  })

  it('shows login form', () => {
    cy.get('form').should('exist')
    cy.get('input[type="email"]').should('exist')
    cy.get('input[type="password"]').should('exist')
    cy.get('button').contains(/sign in|login/i).should('exist')
  })

  it('allows user to login', () => {
    cy.get('input[type="email"]').type('test@example.com')
    cy.get('input[type="password"]').type('password123')
    cy.get('button').contains(/sign in|login/i).click()

    cy.wait('@loginRequest')
    cy.url().should('eq', 'http://localhost:5173/')
  })

  it('shows error on invalid credentials', () => {
    cy.intercept('POST', '/api/users/sign_in', {
      statusCode: 401,
      body: { 
        error: 'Invalid credentials'
      }
    }).as('failedLogin')

    cy.get('input[type="email"]').type('wrong@example.com')
    cy.get('input[type="password"]').type('wrongpass')
    cy.get('button').contains(/sign in|login/i).click()

    cy.wait('@failedLogin')
    cy.contains('Invalid credentials').should('be.visible')
  })
})