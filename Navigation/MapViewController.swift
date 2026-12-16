import UIKit
import MapKit
import CoreLocation

final class MapViewController: UIViewController, CLLocationManagerDelegate, MKMapViewDelegate {
    private let map = MKMapView()
    private let manager = CLLocationManager()
    private var pins: [MKPointAnnotation] = []
    private var route: MKRoute?
    private var directions: MKDirections?
    private var centered = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Карта"
        map.frame = view.bounds
        map.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        map.delegate = self
        map.showsUserLocation = true
        map.showsCompass = true
        map.showsScale = true
        map.showsBuildings = true
        map.showsTraffic = false
        view.addSubview(map)
        let press = UILongPressGestureRecognizer(target: self, action: #selector(addPin(_:)))
        map.addGestureRecognizer(press)
        navigationItem.rightBarButtonItems = [UIBarButtonItem(title: "Очистить", style: .plain, target: self, action: #selector(clear)), UIBarButtonItem(title: "Вид", style: .plain, target: self, action: #selector(style))]
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "location"), style: .plain, target: self, action: #selector(center))
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
        authorize()
    }

    private func authorize() {
        switch CLLocationManager.authorizationStatus() {
        case .notDetermined: manager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways: manager.startUpdatingLocation()
        case .denied, .restricted: alert("Разрешите геолокацию в настройках iOS")
        @unknown default: break
        }
    }
    private func alert(_ message: String) {
        let a = UIAlertController(title: "Карта", message: message, preferredStyle: .alert)
        a.addAction(UIAlertAction(title: "OK", style: .default))
        present(a, animated: true)
    }
    @objc private func addPin(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        let pin = MKPointAnnotation()
        pin.coordinate = map.convert(gesture.location(in: map), toCoordinateFrom: map)
        pin.title = "Точка \(pins.count + 1)"
        pins.append(pin)
        map.addAnnotation(pin)
        buildRoute(to: pin.coordinate)
    }
    @objc private func clear() {
        directions?.cancel()
        directions = nil
        map.removeAnnotations(pins)
        pins.removeAll()
        clearRoute()
    }
    private func clearRoute() {
        if let route = route { map.removeOverlay(route.polyline) }
        route = nil
    }
    private func buildRoute(to target: CLLocationCoordinate2D) {
        guard let origin = manager.location else { alert("Нет текущей геопозиции. Проверьте разрешения."); return }
        directions?.cancel()
        clearRoute()
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: origin.coordinate))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: target))
        request.transportType = .automobile
        let task = MKDirections(request: request)
        directions = task
        task.calculate { [weak self] response, error in
            guard let self = self, self.directions === task else { return }
            guard let route = response?.routes.first else { self.alert(error?.localizedDescription ?? "Маршрут не найден"); return }
            self.route = route
            self.map.addOverlay(route.polyline)
            self.map.setVisibleMapRect(route.polyline.boundingMapRect, edgePadding: UIEdgeInsets(top: 70, left: 40, bottom: 70, right: 40), animated: true)
        }
    }
    @objc private func center() {
        guard let coordinate = manager.location?.coordinate else { authorize(); return }
        map.setRegion(MKCoordinateRegion(center: coordinate, latitudinalMeters: 1500, longitudinalMeters: 1500), animated: true)
    }
    @objc private func style() {
        let sheet = UIAlertController(title: "Внешний вид", message: nil, preferredStyle: .actionSheet)
        let styles: [(String, MKMapType)] = [("Стандартная", .standard), ("Спутник", .satellite), ("Гибрид", .hybrid), ("Приглушённая", .mutedStandard)]
        for (name, type) in styles { sheet.addAction(UIAlertAction(title: name, style: .default) { [weak self] _ in self?.map.mapType = type }) }
        sheet.addAction(UIAlertAction(title: "Пробки вкл/выкл", style: .default) { [weak self] _ in self?.map.showsTraffic.toggle() })
        sheet.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        sheet.popoverPresentationController?.barButtonItem = navigationItem.rightBarButtonItems?.last
        present(sheet, animated: true)
    }
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { authorize() }
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) { authorize() }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard !centered, !locations.isEmpty else { return }
        centered = true
        center()
    }
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        guard let line = overlay as? MKPolyline else { return MKOverlayRenderer(overlay: overlay) }
        let renderer = MKPolylineRenderer(polyline: line)
        renderer.strokeColor = .systemBlue
        renderer.lineWidth = 5
        return renderer
    }
    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
        guard let pin = view.annotation as? MKPointAnnotation, pins.contains(where: { $0 === pin }) else { return }
        buildRoute(to: pin.coordinate)
    }
}
