module.exports = {
  testMatch: ['<rootDir>/tests/simulation.test.js'],
  testEnvironment: 'node',
  roots: ['<rootDir>'],
  collectCoverageFrom: ['analysis/simulation.js'],
  verbose: true,
};