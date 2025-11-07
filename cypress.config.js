const { defineConfig } = require('cypress')

// Try to require optional preprocessors (some projects don't include cucumber/esbuild)
let createBundler, addCucumberPreprocessorPlugin, createEsbuildPlugin
try {
  createBundler = require('@bahmutov/cypress-esbuild-preprocessor')
} catch (e) {
  // optional
}
try {
  ({ addCucumberPreprocessorPlugin } = require('@badeball/cypress-cucumber-preprocessor'))
  ({ createEsbuildPlugin } = require('@badeball/cypress-cucumber-preprocessor/esbuild'))
} catch (e) {
  // optional
}

module.exports = defineConfig({
  video: true,
  videosFolder: 'cypress/videos',
  experimentalInteractiveRunEvents: true,
  e2e: {
  baseUrl: 'http://localhost:5173', // Vite dev server for frontend
    experimentalOriginDependencies: true,
    specPattern: ['cypress/e2e/**/*.cy.{js,ts}', 'cypress/e2e/**/*.feature'],
    supportFile: 'cypress/support/e2e.js',
    defaultCommandTimeout: 15000,
    requestTimeout: 15000,
    async setupNodeEvents(on, config) {
      if (typeof addCucumberPreprocessorPlugin === 'function') {
        await addCucumberPreprocessorPlugin(on, config)
      }

      if (typeof createBundler === 'function' && typeof createEsbuildPlugin === 'function') {
        on('file:preprocessor', createBundler({ plugins: [createEsbuildPlugin(config)] }))
      }

      return config
    },
  },
})
