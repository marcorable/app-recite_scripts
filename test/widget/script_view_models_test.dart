import 'dart:async';

import 'package:maltto/src/features/scripts/data/script_repository.dart';
import 'package:maltto/src/features/scripts/model/script.dart';
import 'package:maltto/src/features/scripts/presentation/script_create_view_model.dart';
import 'package:maltto/src/features/scripts/presentation/script_list_view_model.dart';
import 'package:test/test.dart';

void main() {
  test('추가 ViewModel은 빈 값과 모든 공백을 거부한다', () async {
    final repository = _FakeScriptRepository();
    final viewModel = ScriptCreateViewModel(repository);
    addTearDown(viewModel.dispose);

    expect(await viewModel.save(title: '', body: '내용'), isFalse);
    expect(viewModel.titleError, '제목을 입력하세요.');
    expect(await viewModel.save(title: '제목', body: ' \n\t'), isFalse);
    expect(viewModel.bodyError, '본문을 입력하세요.');
    expect(repository.createCalls, 0);
  });

  test('추가 ViewModel은 긴 원문을 자르거나 로그용 값으로 변환하지 않는다', () async {
    final repository = _FakeScriptRepository();
    final viewModel = ScriptCreateViewModel(repository);
    addTearDown(viewModel.dispose);
    final longBody = List.filled(5000, '직접 쓴 문장 ').join();

    expect(await viewModel.save(title: '긴 대본', body: longBody), isTrue);

    expect(repository.lastCreatedBody, longBody);
  });

  test('목록 ViewModel은 스트림과 삭제 명령을 반영한다', () async {
    final repository = _FakeScriptRepository();
    final viewModel = ScriptListViewModel(repository);
    addTearDown(viewModel.dispose);
    viewModel.load();
    await pumpEventQueue();

    await repository.create(title: '목록 대본', body: '목록에 표시합니다.');
    await pumpEventQueue();
    expect(viewModel.scripts.single.title, '목록 대본');

    expect(await viewModel.deleteScript(viewModel.scripts.single.id), isTrue);
    await pumpEventQueue();
    expect(viewModel.scripts, isEmpty);
  });

  test('목록 ViewModel은 불러오기 실패를 알리고 다시 시도하면 목록을 보여 준다', () async {
    final repository = _FakeScriptRepository()..watchFailures = 1;
    await repository.create(title: '다시 불러올 대본', body: '실패 뒤에 표시합니다.');
    final viewModel = ScriptListViewModel(repository);
    addTearDown(viewModel.dispose);

    viewModel.load();
    await pumpEventQueue();
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.hasLoadError, isTrue);
    expect(viewModel.scripts, isEmpty);

    final retrying = viewModel.retry();
    expect(viewModel.hasLoadError, isTrue);
    await retrying;
    expect(viewModel.isLoading, isTrue);
    expect(viewModel.hasLoadError, isFalse);

    await pumpEventQueue();
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.hasLoadError, isFalse);
    expect(viewModel.scripts.single.title, '다시 불러올 대본');
  });

  test('목록 ViewModel은 삭제에 실패하면 false를 돌려주고 목록을 유지한다', () async {
    final repository = _FakeScriptRepository()..failDelete = true;
    final viewModel = ScriptListViewModel(repository);
    addTearDown(viewModel.dispose);
    viewModel.load();
    await repository.create(title: '남을 대본', body: '삭제되지 않습니다.');
    await pumpEventQueue();

    expect(await viewModel.deleteScript(viewModel.scripts.single.id), isFalse);
    await pumpEventQueue();
    expect(viewModel.scripts.single.title, '남을 대본');
  });
}

final class _FakeScriptRepository implements ScriptRepository {
  final _controller = StreamController<List<Script>>.broadcast();
  final _scripts = <Script>[];
  int createCalls = 0;
  String? lastCreatedBody;
  int watchFailures = 0;
  bool failDelete = false;

  @override
  Stream<List<Script>> watchAll() async* {
    if (watchFailures > 0) {
      watchFailures -= 1;
      throw StateError('불러오기 실패');
    }
    yield List.unmodifiable(_scripts);
    yield* _controller.stream;
  }

  @override
  Future<List<Script>> getAll() async => List.unmodifiable(_scripts);

  @override
  Future<Script> create({required String title, required String body}) async {
    createCalls += 1;
    lastCreatedBody = body;
    final now = DateTime.utc(2026, 10, 31);
    final script = Script(
      id: createCalls,
      title: title,
      body: body,
      createdAt: now,
      updatedAt: now,
    );
    _scripts.insert(0, script);
    _controller.add(List.unmodifiable(_scripts));
    return script;
  }

  @override
  Future<void> delete(int id) async {
    if (failDelete) throw StateError('삭제 실패');
    _scripts.removeWhere((script) => script.id == id);
    _controller.add(List.unmodifiable(_scripts));
  }
}
