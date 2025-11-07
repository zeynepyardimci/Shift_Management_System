# Cypress end-to-end tests

Quick guide to run the Cypress tests added to this project.

Prerequisites

- Node.js and npm installed (project uses npm by default)
- Start the Rails app server (default: http://localhost:3000)

Install Cypress

Run from the project root:

```
npm install cypress --save-dev
```

Verify Cypress binary (optional):

```
npm run cypress:verify
```

Open Cypress GUI

```
npm run cypress:open
```

Run headless tests

```
npm run cypress:run
```

Alternative: run Cypress using Docker (no local install required)

This is useful if WSL networking prevents `npm install` in your environment. It mounts the project into the container and runs the included Cypress binary.

```
# from the host or WSL (ensure Docker is running)
docker run --rm -it -v /home/zeynep/VardiyaSistemi:/e2e -w /e2e cypress/included:12.11.0
```

Notes about the model smoke tests

- A single spec covering the five main models was added at `cypress/e2e/models.spec.js`.
- The tests perform a basic HTTP request to each index path (`/roles`, `/locations`, `/users`, `/shifts`, `/assignments`) and assert a non-error response (status < 400).
- If your app requires authentication, update the specs to perform a login flow first or use API tokens. I can add login helpers if you tell me how to authenticate (Devise, token endpoint, test user credentials, etc.).

Notes

- Make sure your Rails server is running at the address set in `cypress.config.js` (currently `http://localhost:3000`).
- Example test added: `cypress/e2e/home.spec.js` — it performs a basic smoke test of the root path.
