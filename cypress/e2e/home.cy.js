describe('Home page', () => {
  it('loads the home page', () => {
    // Visit root of the app (baseUrl set in cypress.config.js)
    cy.visit('/')
    // Basic smoke check: page rendered (body exists)
    cy.get('body').should('exist')
  })
})
