# Testing dartdap

## Directory layout

- `test/unit/` — Unit tests that do not require a running LDAP server (tagged `unit`).
- `test/integration/` — Integration tests that connect to an LDAP server (tagged `integration`).

## Running tests

To run unit tests (integration tests are skipped by default):

    `dart test`

To run tests from a particular test file, specifying the path to the
test file:

    `dart test test/unit/dn_test.dart`

## Running specific tests using tags or directories

You can run only unit tests using:

```bash
dart test -t unit
# or
dart test test/unit
```

To run integration tests against a running LDAP server:

```bash
dart test -t integration --run-skipped -j 1
# or
dart test --run-skipped -j 1 test/integration
```

(`-j 1` runs integration test suites sequentially so they do not conflict on shared directory entries.)

For more comprehensive testing, an LDAP server is required.

## Test LDAP Server

A sample OpenLDAP
server instance using Docker is the simplest way to execute the test suite.

Run the command:

```bash
./test/etc/openldap.sh start
```

When finished, stop and remove the container with:

```bash
./test/etc/openldap.sh stop
```

The sample server supports both LDAP (1389) and LDAPS (1636). The server uses a dummy certificate, so
you will want to use the bad certificate handler in the `LDAPConnection` setup to ignore any certificate errors.

## Test setup in setup.dart

The LDAP connection used by the tests is configured in `setup.dart`. It defaults to using the OpenLDAP docker image on
ports 1389/1636.

If for some reason you want to test against an alternative LDAP server, edit the connection in this file.

## Adding tests

Place unit tests in `test/unit/` with the `unit` tag at the top of the file:

```dart
@Tags(['unit'])
library;
```

Place integration tests that connect to an LDAP server in `test/integration/` with the `integration` tag:

```dart
@Tags(['integration'])
library;
```

If your test is specialized to a specific type of directory, you may want to create a tag for it. For example,
for ActiveDirectory you could use:

```dart
@Tags(['AD'])
library;
```

Then run your test using  `dart test -t AD`

## Logging

Logging is configured in `setup.dart`. See the comments there for an example of
using heirarichal logging and changing the log levels.