module.exports = {
  testMatch: ['<rootDir>/tests/**/*.test.js'],
  testEnvironment: 'node',
  roots: ['<rootDir>'],
  collectCoverageFrom: [
    'analysis/simulation.js',
    'analysis/shared/**/*.js',
  ],
  transform: {},
  verbose: true,
};
