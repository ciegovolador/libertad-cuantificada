.PHONY: test test-html test-js test-all clean

# Run all test suites
test:
	./run_tests.sh

# Quick HTML structural checks
test-html:
	python -m pytest tests/test_lab_html.py -v --tb=short

# JS logic tests
test-js:
	python -m pytest tests/test_lab_js_logic.py -v --tb=short

# All Python tests
test-all:
	python -m pytest tests/ -v --tb=short

# Clean up
clean:
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name '*.pyc' -delete
