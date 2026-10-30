.PHONY: test test-html test-js test-all clean

# The project venv (build_all.sh / CONTRIBUTING.md) when it exists; plain python3 otherwise.
PY := $(if $(wildcard .venv/bin/python),.venv/bin/python,python3)

# The three lab suites (HTML, JS logic, nav); the whole suite is test-all
test:
	./run_tests.sh

# Quick HTML structural checks
test-html:
	$(PY) -m pytest tests/test_lab_html.py -v --tb=short

# JS logic tests
test-js:
	$(PY) -m pytest tests/test_lab_js_logic.py -v --tb=short

# All Python tests
test-all:
	$(PY) -m pytest tests/ -v --tb=short

# Clean up
clean:
	find . -type d -name __pycache__ -exec rm -rf {} + 2>/dev/null || true
	find . -type f -name '*.pyc' -delete
