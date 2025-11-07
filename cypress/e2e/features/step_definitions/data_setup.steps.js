const { Given } = require('@badeball/cypress-cucumber-preprocessor')

// Data setup steps - create entities for testing
Given('there is a role with name {string}', (name) => {
  cy.request({
    method: 'POST',
    url: 'http://localhost:3000/api/roles',
    body: {
      role: { name }
    },
    failOnStatusCode: false,
  }).then((response) => {
    if (response.status === 201) {
      Cypress.env('lastCreatedId', response.body.id)
      Cypress.env('storedRoleId', response.body.id)
    } else if (response.status === 422) {
      // Role might already exist, try to find it
      cy.request({
        method: 'GET',
        url: 'http://localhost:3000/api/roles',
      }).then((listResponse) => {
        const role = listResponse.body.find(r => r.name === name)
        if (role) {
          Cypress.env('lastCreatedId', role.id)
          Cypress.env('storedRoleId', role.id)
        }
      })
    }
  })
})

Given('there is a location with name {string}', (name) => {
  cy.request({
    method: 'POST',
    url: 'http://localhost:3000/api/locations',
    body: {
      location: {
        name,
        address: `${name} Address`
      }
    },
    failOnStatusCode: false,
  }).then((response) => {
    if (response.status === 201) {
      Cypress.env('lastCreatedId', response.body.id)
      Cypress.env('storedLocationId', response.body.id)
    } else if (response.status === 422) {
      cy.request({
        method: 'GET',
        url: 'http://localhost:3000/api/locations',
      }).then((listResponse) => {
        const location = listResponse.body.find(l => l.name === name)
        if (location) {
          Cypress.env('lastCreatedId', location.id)
          Cypress.env('storedLocationId', location.id)
        }
      })
    }
  })
})

Given('there is a user with name {string}', (name) => {
  const roleId = Cypress.env('storedRoleId') || 1
  cy.request({
    method: 'POST',
    url: 'http://localhost:3000/api/users',
    body: {
      user: {
        name,
        email: `${name.toLowerCase().replace(/\s+/g, '.')}@example.com`,
        role_id: roleId
      }
    },
    failOnStatusCode: false,
  }).then((response) => {
    if (response.status === 201) {
      Cypress.env('lastCreatedId', response.body.id)
      Cypress.env('storedUserId', response.body.id)
    } else if (response.status === 422) {
      cy.request({
        method: 'GET',
        url: 'http://localhost:3000/api/users',
      }).then((listResponse) => {
        const user = listResponse.body.find(u => u.name === name)
        if (user) {
          Cypress.env('lastCreatedId', user.id)
          Cypress.env('storedUserId', user.id)
        }
      })
    }
  })
})

Given('there is a shift with start_time {string}', (startTime) => {
  const locationId = Cypress.env('storedLocationId') || 1
  // Calculate end time (8 hours later)
  const start = new Date(startTime)
  const end = new Date(start.getTime() + 8 * 60 * 60 * 1000)
  const endTime = end.toISOString()
  
  cy.request({
    method: 'POST',
    url: 'http://localhost:3000/api/shifts',
    body: {
      shift: {
        start_time: startTime,
        end_time: endTime,
        location_id: locationId
      }
    },
    failOnStatusCode: false,
  }).then((response) => {
    if (response.status === 201) {
      Cypress.env('lastCreatedId', response.body.id)
      Cypress.env('storedShiftId', response.body.id)
    } else if (response.status === 422) {
      cy.request({
        method: 'GET',
        url: 'http://localhost:3000/api/shifts',
      }).then((listResponse) => {
        const shift = listResponse.body.find(s => {
          if (s.start_time) {
            const shiftStart = new Date(s.start_time)
            return shiftStart.toISOString().includes(startTime.split('T')[0])
          }
          return false
        })
        if (shift) {
          Cypress.env('lastCreatedId', shift.id)
          Cypress.env('storedShiftId', shift.id)
        }
      })
    }
  })
})

Given('there is an assignment with status {string}', (status) => {
  const userId = Cypress.env('storedUserId') || 1
  const shiftId = Cypress.env('storedShiftId') || 1
  cy.request({
    method: 'POST',
    url: 'http://localhost:3000/api/assignments',
    body: {
      assignment: {
        user_id: userId,
        shift_id: shiftId,
        status
      }
    },
    failOnStatusCode: false,
  }).then((response) => {
    if (response.status === 201) {
      Cypress.env('lastCreatedId', response.body.id)
    } else if (response.status === 422) {
      cy.request({
        method: 'GET',
        url: 'http://localhost:3000/api/assignments',
      }).then((listResponse) => {
        const assignment = listResponse.body.find(a => a.status === status)
        if (assignment) {
          Cypress.env('lastCreatedId', assignment.id)
        }
      })
    }
  })
})

Given('the role id is stored as {string}', (alias) => {
  const roleId = Cypress.env('storedRoleId') || 1
  cy.wrap(roleId).as('roleId')
  // Also update env for easy access
  Cypress.env('storedRoleId', roleId)
})

Given('the location id is stored as {string}', (alias) => {
  const locationId = Cypress.env('storedLocationId') || 1
  cy.wrap(locationId).as('locationId')
  Cypress.env('storedLocationId', locationId)
})

Given('the user id is stored as {string}', (alias) => {
  const userId = Cypress.env('storedUserId') || 1
  cy.wrap(userId).as('userId')
  Cypress.env('storedUserId', userId)
})

Given('the shift id is stored as {string}', (alias) => {
  const shiftId = Cypress.env('storedShiftId') || 1
  cy.wrap(shiftId).as('shiftId')
  Cypress.env('storedShiftId', shiftId)
})

