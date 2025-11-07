const { defineParameterType } = require('@badeball/cypress-cucumber-preprocessor')

defineParameterType({
  name: 'int',
  regexp: /\d+/,
  transformer: (s) => parseInt(s, 10),
})

