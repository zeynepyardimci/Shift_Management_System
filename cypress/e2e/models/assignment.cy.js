describe('Assignment model endpoints', () => {
  const url = 'http://localhost:3000/assignments'

  beforeEach(() => {
    cy.intercept('GET', url, { statusCode: 200, body: [{ id: 1, name: 'Sample' }] }).as('getAssignments')
  })

  it('GET /assignments should return 200 (stubbed)', () => {
    cy.wrap(fetch(url))
    cy.window().then((win) => {
      return win.fetch(url).then((resp) => {
        expect(resp.status).to.equal(200)
        return resp.json()
      }).then((body) => {
        expect(body).to.be.an('array')
      })
    })
    cy.wait('@getAssignments')
  })
})
