import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:solacliq/app/dev/demo_local_api.dart';
import 'package:solacliq/app/dev/mock_persona.dart';

void main() {
  const fixtures = <String, Object?>{
    'GET /me': {
      'status': 200,
      'examples': {
        'worker': {'name': 'Illustrative worker'},
        'sales': {'name': 'Illustrative sales'},
      },
    },
    'POST /orgs/{org_id}/expenses': {
      'status': 201,
      'examples': {
        'default': {'id': 'demo-expense'},
      },
    },
  };

  late MockPersonaInterceptor persona;
  late DemoLocalApiAdapter adapter;
  late Dio dio;

  setUp(() {
    persona = MockPersonaInterceptor(MockPersona.worker);
    adapter = DemoLocalApiAdapter(fixtures: fixtures, persona: persona);
    dio = Dio(BaseOptions(baseUrl: 'demo://local-only'))
      ..httpClientAdapter = adapter
      ..interceptors.add(persona);
  });

  tearDown(() {
    dio.close(force: true);
    persona.dispose();
  });

  test('returns persona fixtures without a network transport', () async {
    final response = await dio.get<Map<String, Object?>>('/me');
    expect(response.data?['name'], 'Illustrative worker');

    persona.persona.value = MockPersona.sales;
    final sales = await dio.get<Map<String, Object?>>('/me');
    expect(sales.data?['name'], 'Illustrative sales');
  });

  test('simulates successful writes in volatile memory', () async {
    final response = await dio.post<Map<String, Object?>>(
      '/orgs/org-1/expenses',
      data: {'amount_paise': 12000},
    );

    expect(response.statusCode, 201);
    expect(adapter.submissions, hasLength(1));
    expect(adapter.submissions.single.path, '/orgs/org-1/expenses');
    expect(adapter.submissions.single.body, {'amount_paise': 12000});
  });

  test('unknown routes fail locally rather than reaching a server', () async {
    await expectLater(
      dio.get<void>('/unlisted'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'statusCode',
          501,
        ),
      ),
    );
  });
}
