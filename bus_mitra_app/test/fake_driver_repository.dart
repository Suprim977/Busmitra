import 'package:bus_mitra/features/driver/driver_repository.dart';

class FakeDriverRepository implements DriverRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
