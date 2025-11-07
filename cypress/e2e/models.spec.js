const routes = [
  { name: 'Roles', path: '/roles' },
  { name: 'Locations', path: '/locations' },
  { name: 'Users', path: '/users' },
  { name: 'Shifts', path: '/shifts' },
  { name: 'Assignments', path: '/assignments' },
]

describe('Basic model endpoints smoke tests', () => {
  // These are simple smoke checks that the route responds (200-399).
  // If your app requires auth, adjust these tests to perform a login first.
  routes.forEach((r) => {
    it(`requests ${r.name} index (${r.path})`, () => {
      cy.request({ url: r.path, failOnStatusCode: false }).then((resp) => {
        // Accept any successful or redirect status (<400). If your app returns 401/403
        // when unauthenticated, update the test to log in first.
        expect(resp.status).to.be.lessThan(400)
      })
    })
  })
})
