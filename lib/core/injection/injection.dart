import 'package:injectable/injectable.dart';
import 'package:get_it/get_it.dart';
import 'injection.config.dart' as injection_config;


final getIt = GetIt.instance;  
  
@InjectableInit(  
  initializerName: r'$init', // default  
  preferRelativeImports: true, // default  
  asExtension: true, // default  
)  
Future<void> configureDependencies() => getIt.$init();