import 'dart:convert';

import 'package:autotouch/autotouch.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

http.Response _jsonResponse(
  Object body, {
  int statusCode = 200,
  Map<String, String> headers = const <String, String>{},
}) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: <String, String>{
      'content-type': 'application/json',
      ...headers,
    },
  );
}

void main() {
  group('AutotouchClient configuration', () {
    test('rejects blank apiKey with AutotouchAuthException', () {
      expect(
        () => AutotouchClient(apiKey: '   '),
        throwsA(isA<AutotouchAuthException>()),
      );
    });

    test('rejects invalid baseUrl with AutotouchException', () {
      expect(
        () => AutotouchClient(apiKey: 'key_123', baseUrl: 'ftp://example.com'),
        throwsA(isA<AutotouchException>()),
      );
    });

    test('rejects non-positive timeout with AutotouchException', () {
      expect(
        () => AutotouchClient(
          apiKey: 'key_123',
          timeout: Duration.zero,
        ),
        throwsA(isA<AutotouchException>()),
      );
    });

    test('strips trailing slashes from baseUrl and sends default headers',
        () async {
      late http.Request captured;
      final mock = MockClient((request) async {
        captured = request;
        return _jsonResponse(<String, Object?>{
          'ok': true,
          'email': 'rep@acme.com',
          'granted_scopes': <String>['leads:read'],
        });
      });

      final client = AutotouchClient(
        apiKey: '  at_test_key  ',
        baseUrl: 'https://custom.autotouch.ai/api///',
        httpClient: mock,
        defaultHeaders: const <String, String>{'X-Custom': 'yes'},
      );

      final result = await client.auth.check();

      expect(client.baseUrl, equals('https://custom.autotouch.ai/api'));
      expect(captured.method, equals('GET'));
      expect(
        captured.url.toString(),
        equals('https://custom.autotouch.ai/api/auth/check'),
      );
      expect(captured.headers['Authorization'], equals('Bearer at_test_key'));
      expect(captured.headers['Accept'], equals('application/json'));
      expect(captured.headers['User-Agent'], equals('autotouch-dart/0.1.0'));
      expect(captured.headers['X-Custom'], equals('yes'));
      expect(result.ok, isTrue);
      expect(result.email, equals('rep@acme.com'));
      expect(result.grantedScopes, equals(<String>['leads:read']));
    });
  });

  group('AuthResource', () {
    test('check() calls GET /auth/check and parses metadata', () async {
      final mock = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/auth/check'));
        return _jsonResponse(<String, Object?>{
          'ok': true,
          'auth_type': 'developer_api_key',
          'user_id': 'usr_1',
          'email': 'alex@acme.com',
          'organization_id': 'org_1',
          'api_key_id': 'key_1',
          'api_key_name': 'CI Key',
          'granted_scopes': <String>['leads:read', 'leads:write'],
          'missing_sales_scopes': null,
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final auth = await client.auth.check();

      expect(auth.ok, isTrue);
      expect(auth.authType, equals('developer_api_key'));
      expect(auth.userId, equals('usr_1'));
      expect(auth.organizationId, equals('org_1'));
      expect(auth.apiKeyId, equals('key_1'));
      expect(auth.apiKeyName, equals('CI Key'));
      expect(auth.grantedScopes, equals(<String>['leads:read', 'leads:write']));
      expect(auth.missingSalesScopes, isNull);
    });
  });

  group('LeadsResource', () {
    test('create() sends POST /leads/ and parses Lead', () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/leads/'));
        expect(request.headers['Content-Type'], startsWith('application/json'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'id': 'lead_1',
          'email': 'alex@acme.com',
          'first_name': 'Alex',
          'last_name': 'Rivera',
          'title': 'VP of Sales',
          'company_name': 'Acme Corp',
          'company_domain': 'acme.com',
          'lead_status': 'qualified',
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final lead = await client.leads.create(
        email: 'alex@acme.com',
        firstName: 'Alex',
        lastName: 'Rivera',
        title: 'VP of Sales',
        companyName: 'Acme Corp',
        companyDomain: 'acme.com',
        leadStatus: 'qualified',
      );

      expect(sentBody['email'], equals('alex@acme.com'));
      expect(sentBody['first_name'], equals('Alex'));
      expect(sentBody['company_domain'], equals('acme.com'));
      expect(lead.id, equals('lead_1'));
      expect(lead.primaryEmail, equals('alex@acme.com'));
      expect(lead.title, equals('VP of Sales'));
    });

    test('get() calls GET /leads/{id} with URL-encoded ID', () async {
      final mock = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.toString(), endsWith('/leads/lead%2F42'));
        return _jsonResponse(<String, Object?>{
          '_id': 'lead/42',
          'email_addresses': <Object>[
            <String, Object?>{'address': 'alex@acme.com', 'primary': true},
          ],
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final lead = await client.leads.get('lead/42');

      expect(lead.id, equals('lead/42'));
      expect(lead.primaryEmail, equals('alex@acme.com'));
      expect(lead.emailAddresses.single.address, equals('alex@acme.com'));
    });

    test('update() sends PUT /leads/{id} with scalar profile fields', () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, equals('/api/leads/lead_1'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'id': 'lead_1',
          'title': 'SVP of Sales',
          'lead_status': 'contacting',
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final updated = await client.leads.update(
        'lead_1',
        title: 'SVP of Sales',
        leadStatus: 'contacting',
      );

      expect(
        sentBody,
        equals(<String, Object?>{
          'title': 'SVP of Sales',
          'lead_status': 'contacting',
        }),
      );
      expect(updated.title, equals('SVP of Sales'));
    });

    test('addContactChannels() posts to /leads/{id}/contact-channels',
        () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/leads/lead_1/contact-channels'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'lead': <String, Object?>{
            'id': 'lead_1',
            'email_addresses': <Object>[
              <String, Object?>{'address': 'alex@acme.com'},
              <String, Object?>{'address': 'alex.rivera@acme.com'},
            ],
            'phone_numbers': <Object>[
              <String, Object?>{'number': '+14155550199', 'type': 'mobile'},
            ],
          },
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final result = await client.leads.addContactChannels(
        'lead_1',
        emails: <Object>[
          'alex.rivera@acme.com',
          const EmailAddressEntry(address: 'alt@acme.com', type: 'work'),
        ],
        phones: <Object>['+14155550199'],
      );

      expect(
        sentBody['emails'],
        equals(<Object>[
          'alex.rivera@acme.com',
          <String, Object?>{'address': 'alt@acme.com', 'type': 'work'},
        ]),
      );
      expect(sentBody['phones'], equals(<Object>['+14155550199']));
      expect(result.lead?.emailAddresses.length, equals(2));
      expect(
        result.lead?.phoneNumbers.single.resolvedNumber,
        equals('+14155550199'),
      );
    });

    test('addContactChannels() rejects empty input', () async {
      final mock = MockClient((_) async => _jsonResponse(<String, Object?>{}));
      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      await expectLater(
        client.leads.addContactChannels('lead_1'),
        throwsArgumentError,
      );
    });

    test('query() sends POST /leads/query and reads email_addresses[].address',
        () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/leads/query'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'leads': <Object>[
            <String, Object?>{
              'id': 'lead_1',
              'email_addresses': <Object>[
                <String, Object?>{'address': 'alex@acme.com', 'verified': true},
              ],
            },
          ],
          'next_cursor': 'cur_2',
          'has_more': true,
          'total_count': 42,
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final page = await client.leads.query(
        search: 'acme.com',
        limit: 10,
        cursor: 'cur_1',
        includeCount: true,
      );

      expect(
        sentBody['pagination'],
        equals(<String, Object?>{'limit': 10, 'cursor': 'cur_1'}),
      );
      expect(sentBody['search'], equals('acme.com'));
      expect(sentBody['include_count'], isTrue);
      expect(page.leads.single.primaryEmail, equals('alex@acme.com'));
      expect(page.nextCursor, equals('cur_2'));
      expect(page.hasMore, isTrue);
      expect(page.totalCount, equals(42));
    });

    test('upsertByEmail() updates existing lead matched via email_addresses',
        () async {
      final calls = <String>[];
      late Map<String, Object?> putBody;

      final mock = MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        if (request.method == 'POST' &&
            request.url.path == '/api/leads/query') {
          return _jsonResponse(<String, Object?>{
            'leads': <Object>[
              <String, Object?>{
                'id': 'lead_other',
                'email_addresses': <Object>[
                  <String, Object?>{'address': 'other@acme.com'},
                ],
              },
              <String, Object?>{
                'id': 'lead_match',
                'email_addresses': <Object>[
                  <String, Object?>{'address': 'Alex@Acme.com'},
                ],
              },
            ],
          });
        }
        if (request.method == 'PUT' &&
            request.url.path == '/api/leads/lead_match') {
          putBody = jsonDecode(request.body) as Map<String, Object?>;
          return _jsonResponse(<String, Object?>{
            'id': 'lead_match',
            'title': 'CRO',
            'company_name': 'Acme Corp',
          });
        }
        fail('Unexpected request: ${request.method} ${request.url.path}');
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final lead = await client.leads.upsertByEmail(
        'alex@acme.com',
        title: 'CRO',
        companyName: 'Acme Corp',
        phoneNumber: '+14155550100',
        customFields: const <String, Object?>{'tier': 'enterprise'},
      );

      expect(
        calls,
        equals(<String>['POST /api/leads/query', 'PUT /api/leads/lead_match']),
      );
      expect(
        putBody,
        equals(<String, Object?>{
          'title': 'CRO',
          'company_name': 'Acme Corp',
        }),
      );
      expect(lead.id, equals('lead_match'));
      expect(lead.title, equals('CRO'));
    });

    test('upsertByEmail() creates new lead when no exact email match exists',
        () async {
      final calls = <String>[];
      late Map<String, Object?> createBody;

      final mock = MockClient((request) async {
        calls.add('${request.method} ${request.url.path}');
        if (request.method == 'POST' &&
            request.url.path == '/api/leads/query') {
          return _jsonResponse(<String, Object?>{'leads': <Object>[]});
        }
        if (request.method == 'POST' && request.url.path == '/api/leads/') {
          createBody = jsonDecode(request.body) as Map<String, Object?>;
          return _jsonResponse(<String, Object?>{
            'id': 'lead_new',
            'email': 'new@acme.com',
            'title': 'VP of Sales',
          });
        }
        fail('Unexpected request: ${request.method} ${request.url.path}');
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final lead = await client.leads.upsertByEmail(
        'new@acme.com',
        title: 'VP of Sales',
        phoneNumber: '+14155550100',
      );

      expect(
        calls,
        equals(<String>['POST /api/leads/query', 'POST /api/leads/']),
      );
      expect(createBody['email'], equals('new@acme.com'));
      expect(createBody['phone_number'], equals('+14155550100'));
      expect(lead.id, equals('lead_new'));
    });

    test('delete() sends POST /leads/delete with selection payload', () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/leads/delete'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'success': true,
          'status': 'queued',
          'queued_count': 2,
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final res = await client.leads.delete(<String>[
        'lead_1',
        ' lead_2 ',
        'lead_1',
      ]);

      expect(
        sentBody,
        equals(<String, Object?>{
          'selection': <String, Object?>{
            'mode': 'ids',
            'ids': <String>['lead_1', 'lead_2'],
          },
        }),
      );
      expect(res.success, isTrue);
      expect(res.status, equals('queued'));
      expect(res.queuedCount, equals(2));
    });
  });

  group('CompaniesResource', () {
    test('create() serializes numeric employeeCount as string', () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/companies/'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'id': 'comp_1',
          'name': 'Acme Corp',
          'domain': 'acme.com',
          'employee_count': '120',
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final company = await client.companies.create(
        name: 'Acme Corp',
        domain: 'acme.com',
        employeeCount: 120,
      );

      expect(sentBody['employee_count'], equals('120'));
      expect(sentBody['employee_count'], isA<String>());
      expect(company.id, equals('comp_1'));
      expect(company.employeeCount, equals('120'));
    });

    test('get() calls GET /companies/{id}', () async {
      final mock = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/companies/comp_1'));
        return _jsonResponse(<String, Object?>{
          'id': 'comp_1',
          'name': 'Acme Corp',
          'domain': 'acme.com',
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final company = await client.companies.get('comp_1');
      expect(company.name, equals('Acme Corp'));
      expect(company.domain, equals('acme.com'));
    });

    test('update() sends PATCH /companies/{id} and rejects domain in extra',
        () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('PATCH'));
        expect(request.url.path, equals('/api/companies/comp_1'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'id': 'comp_1',
          'industry': 'B2B SaaS',
          'employee_count': '250',
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);

      await expectLater(
        client.companies.update(
          'comp_1',
          extra: const <String, Object?>{'domain': 'other.com'},
        ),
        throwsArgumentError,
      );

      final updated = await client.companies.update(
        'comp_1',
        industry: 'B2B SaaS',
        employeeCount: 250,
      );

      expect(
        sentBody,
        equals(<String, Object?>{
          'industry': 'B2B SaaS',
          'employee_count': '250',
        }),
      );
      expect(updated.industry, equals('B2B SaaS'));
      expect(updated.employeeCount, equals('250'));
    });

    test('query() sends POST /companies/query', () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/companies/query'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'companies': <Object>[
            <String, Object?>{
              'id': 'comp_1',
              'name': 'Acme Corp',
              'domain': 'acme.com',
            },
          ],
          'has_more': false,
          'total_count': 1,
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final page = await client.companies.query(
        search: 'acme.com',
        qualifiedOnly: true,
        limit: 15,
      );

      expect(sentBody['search'], equals('acme.com'));
      expect(sentBody['qualified_only'], isTrue);
      expect(sentBody['limit'], equals(15));
      expect(page.companies.single.id, equals('comp_1'));
      expect(page.totalCount, equals(1));
    });

    test('delete() sends POST /companies/delete with selection payload',
        () async {
      late Map<String, Object?> sentBody;
      final mock = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/companies/delete'));
        sentBody = jsonDecode(request.body) as Map<String, Object?>;
        return _jsonResponse(<String, Object?>{
          'success': true,
          'matched_count': 1,
        });
      });

      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);
      final res = await client.companies.delete(<String>['comp_1']);

      expect(
        sentBody,
        equals(<String, Object?>{
          'selection': <String, Object?>{
            'mode': 'ids',
            'ids': <String>['comp_1'],
          },
        }),
      );
      expect(res.success, isTrue);
      expect(res.matchedCount, equals(1));
    });
  });

  group('Error handling', () {
    test('throws AutotouchAuthException on 401 and 403', () async {
      final mock401 = MockClient((_) async {
        return _jsonResponse(
          <String, Object?>{'detail': 'Invalid API key'},
          statusCode: 401,
          headers: const <String, String>{'x-request-id': 'req_401'},
        );
      });
      final client401 = AutotouchClient(apiKey: 'bad', httpClient: mock401);

      await expectLater(
        client401.auth.check(),
        throwsA(
          isA<AutotouchAuthException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.requestId, 'requestId', 'req_401')
              .having((e) => e.message, 'message', contains('Invalid API key')),
        ),
      );

      final mock403 = MockClient((_) async {
        return _jsonResponse(
          <String, Object?>{'detail': 'Missing required scope'},
          statusCode: 403,
        );
      });
      final client403 = AutotouchClient(apiKey: 'scoped', httpClient: mock403);

      await expectLater(
        client403.auth.check(),
        throwsA(
          isA<AutotouchAuthException>()
              .having((e) => e.statusCode, 'statusCode', 403),
        ),
      );
    });

    test('throws AutotouchApiException with formatted validation details',
        () async {
      final mock = MockClient((_) async {
        return _jsonResponse(
          <String, Object?>{
            'detail': <Object>[
              <String, Object?>{
                'loc': <String>['body', 'email'],
                'msg': 'value is not a valid email address',
              },
            ],
          },
          statusCode: 422,
          headers: const <String, String>{'x-request-id': 'req_422'},
        );
      });
      final client = AutotouchClient(apiKey: 'at_key', httpClient: mock);

      await expectLater(
        client.leads.create(email: 'not-an-email'),
        throwsA(
          isA<AutotouchApiException>()
              .having((e) => e.statusCode, 'statusCode', 422)
              .having((e) => e.requestId, 'requestId', 'req_422')
              .having(
                (e) => e.message,
                'message',
                contains('body.email: value is not a valid email address'),
              ),
        ),
      );
    });

    test('wraps network errors and timeouts in AutotouchException', () async {
      final networkMock = MockClient((_) async {
        throw http.ClientException('connection reset');
      });
      final networkClient = AutotouchClient(
        apiKey: 'at_key',
        httpClient: networkMock,
      );

      await expectLater(
        networkClient.auth.check(),
        throwsA(
          isA<AutotouchException>().having(
            (e) => e.message,
            'message',
            contains('connection reset'),
          ),
        ),
      );

      final slowMock = MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        return _jsonResponse(<String, Object?>{'ok': true});
      });
      final timeoutClient = AutotouchClient(
        apiKey: 'at_key',
        timeout: const Duration(milliseconds: 10),
        httpClient: slowMock,
      );

      await expectLater(
        timeoutClient.auth.check(),
        throwsA(
          isA<AutotouchException>().having(
            (e) => e.message,
            'message',
            contains('timed out'),
          ),
        ),
      );
    });
  });
}
