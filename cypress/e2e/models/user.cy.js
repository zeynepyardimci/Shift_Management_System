describe('User model endpoints', () => {
  const url = 'http://localhost:3000/users'

  beforeEach(() => {
    cy.intercept('GET', url, { statusCode: 200, body: [{ id: 1, name: 'Sample' }] }).as('getUsers')
  })

  it('GET /users should return 200 (stubbed)', () => {
    cy.wrap(fetch(url))
    cy.window().then((win) => {
      return win.fetch(url).then((resp) => {
        expect(resp.status).to.equal(200)
        return resp.json()
      }).then((body) => {
        expect(body).to.be.an('array')
      })
    })
    cy.wait('@getUsers')
  })
})
