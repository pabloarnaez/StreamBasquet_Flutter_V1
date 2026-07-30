import '../../../../../core/supabase/supabase_datasource_helper.dart';
import '../../../domain/entities/person.dart';

class SupabasePersonDatasource extends SupabaseDatasourceHelper<Person> {
  SupabasePersonDatasource() : super('persons');
}
