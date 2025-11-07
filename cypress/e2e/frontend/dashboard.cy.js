describe('Dashboard Page', () => {
  beforeEach(() => {
    // Mock authentication
    cy.intercept('GET', '/api/users/me', {
      statusCode: 200,
      body: {
        data: { 
          id: 1, 
          email: 'test@example.com',
          name: 'Test User',
          role: 'admin'
        }
      }
    })

    // Mock counts
    cy.intercept('GET', '/api/shifts', {
      statusCode: 200,
      body: { data: Array(10).fill({ id: 1, start_time: '2025-11-07', end_time: '2025-11-08' }) }
    })
    cy.intercept('GET', '/api/assignments', {
      statusCode: 200,
      body: { data: Array(8).fill({ id: 1, user_id: 1, shift_id: 1 }) }
    })
    cy.intercept('GET', '/api/users', {
      statusCode: 200,
      body: { data: Array(5).fill({ id: 1, email: 'user@example.com', name: 'User' }) }
    })
    cy.intercept('GET', '/api/locations', {
      statusCode: 200,
      body: { data: Array(3).fill({ id: 1, name: 'Location 1' }) }
    })

    cy.visit('/dashboard')
  })

  it('displays dashboard statistics', () => {
    cy.wait('@dashboardStats')
    cy.contains('Total Shifts').should('exist')
    cy.contains('10').should('exist')
    cy.contains('Total Assignments').should('exist')
    cy.contains('8').should('exist')
    cy.contains('Total Users').should('exist')
    cy.contains('5').should('exist')
    cy.contains('Total Locations').should('exist')
    cy.contains('3').should('exist')
  })

  it('navigates to different sections', () => {
    cy.get('a[href="/shifts"]').click()
    cy.url().should('include', '/shifts')

    cy.get('a[href="/assignments"]').click()
    cy.url().should('include', '/assignments')

    cy.get('a[href="/users"]').click()
    cy.url().should('include', '/users')

    cy.get('a[href="/locations"]').click()
    cy.url().should('include', '/locations')
  })
})