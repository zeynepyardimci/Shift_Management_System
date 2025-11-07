const resources = [
  { name: 'shifts', path: '/shifts' },
  { name: 'users', path: '/users' },
  { name: 'locations', path: '/locations' },
  { name: 'assignments', path: '/assignments' },
  { name: 'roles', path: '/roles' }
]

describe('CRUD Operations', () => {
  beforeEach(() => {
    // Setup: Login before tests
    cy.request('POST', '/api/login', {
      email: 'test@example.com',
      password: 'password123'
    })
  })

  resources.forEach(resource => {
    describe(`${resource.name} management`, () => {
      it(`can view ${resource.name} list`, () => {
        cy.visit(resource.path)
        cy.get(`[data-testid=${resource.name}-table]`).should('exist')
      })

      it(`can create new ${resource.name}`, () => {
        cy.visit(resource.path)
        cy.get(`[data-testid=new-${resource.name}-button]`).click()
        cy.get(`[data-testid=${resource.name}-form]`).should('exist')
        // Form submission will be specific to each resource type
      })

      it(`can edit existing ${resource.name}`, () => {
        cy.visit(resource.path)
        cy.get(`[data-testid=${resource.name}-edit-button]`).first().click()
        cy.get(`[data-testid=${resource.name}-form]`).should('exist')
      })

      it(`can delete ${resource.name}`, () => {
        cy.visit(resource.path)
        cy.get(`[data-testid=${resource.name}-delete-button]`).first().click()
        cy.get('[data-testid=confirm-delete]').click()
        // Should show success message
        cy.get('[data-testid=toast-success]').should('exist')
      })
    })
  })
})