//
//  ImageListPresenter.swift
//  ImageFeed
//
//  Created by Olya on 15.12.2026.
//

import Foundation
protocol ImagesListViewControllerProtocol: AnyObject {
    var presenter: ImagesListPresenterProtocol? { get set }
    func updateTableViewAnimated()
}

protocol ImagesListPresenterProtocol {
    var view: ImagesListViewControllerProtocol? { get set }
    func viewDidLoad()
}

final class ImagesListPresenter: ImagesListPresenterProtocol {
    weak var view: ImagesListViewControllerProtocol?
    
    private let imagesListService: ImagesListService
    
    init(imagesListService: ImagesListService = .shared) {
        self.imagesListService = imagesListService
    }
    func viewDidLoad() {
        
    }
    func updateTableView() {
        view?.updateTableViewAnimated()
    }
}
