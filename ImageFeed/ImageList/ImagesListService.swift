import Foundation

final class ImagesListService {
    static let shared = ImagesListService()
    private init() {}
    
    static let didChangeNotification = Notification.Name(rawValue: "ImagesListServiceDidChange")
    private(set) var photos: [Photo] = []
    
    private var lastLoadedPage: Int?
    private let urlSession: URLSession.shared
    private var task: URLSessionTask?
    private let dateFormatter = ISO8601DateFormatter()
    
    func fetchPhotosNextPage() {
        if task != nil {
            return
        }
        let nextPage = (lastLoadedPage ?? 0) + 1
        guard let token = OAuth2TokenStorage().token,
              let url = URL(string: "https://api.unsplash.com/photos?page=\(nextPage)") else {
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        task = urlSession.data(for: request) { [weak self] (result: Result<Data, Error>) in
        guard let self = self else { return }
            switch result {
            case .success(let data):
                do {
                    let decoder = JSONDecoder()
                    let photoResults = try decoder.decode([PhotoResult].self, from: data)
                    let newPhotos = photoResults.map { result in
                        Photo( id: result.id,
                               size: CGSize(width: result.width, height: result.height),
                               createdAt: self.dateFormatter.date(from: result.createdAt ?? ""),
                               welcomeDescription: result.description,
                               thumbImageURL: result.urls.small,
                               largeImageURL: result.urls.full,
                               isLiked: result.likedByUser
                        )
                    }
                    DispatchQueue.main.async {
                        self.lastLoadedPage = nextPage
                        self.photos.append(contentsOf: newPhotos)
                        NotificationCenter.default.post(name: ImagesListService.didChangeNotification, object: self)
                    }
                } catch {
                    print("[ImagesListService] Ошибка декодирования: \(error)")
                }
            case .failure(let error):
                print("[ImagesListService] Сетевая ошибка: \(error)")
            }
            self.task = nil
        }
        task?.resume()
    }
    
}
