import '../models/service_models.dart';

abstract final class ServiceMockData {
  static const catalog = <WashServiceDto>[
    WashServiceDto(
      id: 'svc_car_basic',
      name: 'Basic Car Wash',
      priceIdr: 45000,
      vehicleType: 'CAR',
      description: 'Exterior wash + vacuum',
    ),
    WashServiceDto(
      id: 'svc_car_detail',
      name: 'Car Detailing',
      priceIdr: 150000,
      vehicleType: 'CAR',
      description: 'Full interior + exterior detail',
    ),
    WashServiceDto(
      id: 'svc_car_wax',
      name: 'Car Wax',
      priceIdr: 85000,
      vehicleType: 'CAR',
    ),
    WashServiceDto(
      id: 'svc_motor_basic',
      name: 'Motorcycle Wash',
      priceIdr: 25000,
      vehicleType: 'MOTORCYCLE',
    ),
    WashServiceDto(
      id: 'svc_motor_detail',
      name: 'Motorcycle Detailing',
      priceIdr: 65000,
      vehicleType: 'MOTORCYCLE',
    ),
  ];
}
