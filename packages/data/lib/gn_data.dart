/// Repositories over the Supabase backend. The only package that may import
/// Supabase.
library;

export 'src/auth/session_store.dart';
export 'src/auth/supabase_auth_repository.dart' show SupabaseAuthRepository;
export 'src/backend_config.dart';
export 'src/remote/backend.dart';
export 'src/rooms/live/supabase_room_channels.dart';
export 'src/rooms/supabase_game_moves.dart';
export 'src/rooms/supabase_matchmaking_repository.dart';
export 'src/rooms/supabase_rooms_repository.dart';
