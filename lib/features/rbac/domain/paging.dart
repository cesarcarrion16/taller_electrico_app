class UsersQuery {
  final String query;
  final int page;
  final int perPage;

  const UsersQuery({this.query = '', this.page = 1, this.perPage = 20});

  UsersQuery copyWith({String? query, int? page, int? perPage}) {
    return UsersQuery(
      query: query ?? this.query,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UsersQuery && other.query == query && other.page == page && other.perPage == perPage;
  }

  @override
  int get hashCode => Object.hash(query, page, perPage);
}

class RoleUsersQuery extends UsersQuery {
  final int roleId;

  const RoleUsersQuery({required this.roleId, super.query = '', super.page = 1, super.perPage = 20});

  @override
  bool operator ==(Object other) {
    return other is RoleUsersQuery && other.roleId == roleId && super == other;
  }

  @override
  int get hashCode => Object.hash(roleId, super.hashCode);
}
