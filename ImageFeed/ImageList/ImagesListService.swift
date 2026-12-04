//  ImageListService.swift
//  ImageFeed
//
//  Created by Olya on 02.10.2026.
//


import Foundation
import CoreGraphics
final class ImagesListService {
    static let shared = ImagesListService()
    private init() {}
    
    static let didChangeNotification = Notification.Name("ImagesListServiceDidChange")
    private(set) var photos: [Photo] = []
    
    private var lastLoadedPage: Int?
    private let urlSession: URLSession = URLSession.shared
    private var task: URLSessionTask?
    private let dateFormatter = ISO8601DateFormatter()
    
    func fetchPhotosNextPage() {
        guard task == nil else {
            return
        }
        let nextPage = (lastLoadedPage ?? 0) + 1
        guard let token = OAuth2TokenStorage().token,
              let url = URL(string: "https://api.unsplash.com/photos?page=\(nextPage)") else {
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = HTTPMethod.get.rawValue
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let task = urlSession.data(for: request) { [weak self] (result: Result<Data, Error>) in
            guard let self else { return }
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
        self.task = task
        task.resume()
    }
    func changeLike(photoId: String, isLike: Bool, _ completion: @escaping (Result<Void, Error>) -> Void) {
        guard let token = OAuth2TokenStorage().token else {
            completion( .failure(NetworkError.invalidRequest))
            return
        }
        guard let url = URL(string: "https://api.unsplash.com/photos/\(photoId)/like") else {
            completion( .failure(NetworkError.invalidRequest))
            return
        }
        var request = URLRequest(url: url)
        request.httpMethod = isLike ? HTTPMethod.post.rawValue : HTTPMethod.delete.rawValue
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let task = urlSession.data(for: request) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success:
                if let index = self.photos.firstIndex(where: { $0.id == photoId }) {
                    let photo = self.photos[index]
                    print("debug: \(photo.isLiked)")
                    let newPhoto = Photo(id: photo.id,
                                         size: photo.size,
                                         createdAt: photo.createdAt,
                                         welcomeDescription: photo.welcomeDescription,
                                         thumbImageURL: photo.thumbImageURL,
                                         largeImageURL: photo.largeImageURL,
                                         isLiked: !photo.isLiked)
                    print("debug: \(newPhoto.isLiked)")
                    self.photos[index] = newPhoto
                }
                completion( .success(()))
            case .failure(let error):
                print("[ImagesListService] Ошибка изменения лайка: \(error)")
                completion( .failure(error))
            }
        }
        task.resume()
    }
    
}
