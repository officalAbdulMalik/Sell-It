abstract class AuthRemoteDataSource {
  Future<void> login(String email, String password);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  // TODO: Inject HTTP client or Firebase instance here
  
  @override
  Future<void> login(String email, String password) async {
    // Implement API/Firebase call here
  }
}
