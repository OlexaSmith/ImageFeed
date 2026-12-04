
import UIKit
import Kingfisher
final class SingleImageViewController: UIViewController {
    
    var imageURL: String? {
        didSet {
            guard isViewLoaded, let imageURL = imageURL, let url = URL(string: imageURL) else { return }
            loadImage(from: url)
        }
    }
    @IBOutlet var scrollView: UIScrollView!
    
    @IBOutlet var imageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        scrollView.minimumZoomScale = 0.1
        scrollView.maximumZoomScale = 1.25
        
        if let imageURL = imageURL, let url = URL(string: imageURL) {
            loadImage(from: url)
        }
    }
    private func loadImage(from url: URL) {
        UIBlockingProgressHUD.show()
        imageView.kf.setImage(with: url) { [weak self] result in
            UIBlockingProgressHUD.dismiss()
            guard let self else { return }
            switch result {
            case .success(let imageResult):
                let image = imageResult.image
                self.imageView.frame.size = image.size
                self.rescaleAndCenterImageInScrollView(image: image)
            case .failure(let error):
                print("Ошибка загрузки картинки: \(error)")
                self.showError()
            }
        }
    }
func showError() {
    let alert = UIAlertController(title: "Что-то пошло не так", message: "Попробовать еще раз?", preferredStyle: .alert)
    let cancelAction = UIAlertAction(title: "Не надо", style: .cancel)
    let retryAction = UIAlertAction(title: "Повторить", style: .default) { [weak self] _ in
        guard let self = self, let imageURL = self.imageURL, let url = URL(string: imageURL) else { return }
        self.loadImage(from: url)
    }
    alert.addAction(cancelAction)
    alert.addAction(retryAction)
    present(alert, animated: true)
    }
    
@IBAction func didTapBackButton() {
    dismiss(animated: true , completion: nil)
}
@IBAction func didTapShareButton(_sender: UIButton) {
    guard let image = imageView.image else { return }
    let share = UIActivityViewController(
        activityItems: [image],
        applicationActivities: nil
    )
    present(share, animated: true, completion: nil)
}
private func rescaleAndCenterImageInScrollView(image: UIImage) {
    let minZoomScale = scrollView.minimumZoomScale
    let maxZoomScale = scrollView.maximumZoomScale
    view.layoutIfNeeded()
    let visibleRectSize = scrollView.bounds.size
    let imageSize = image.size
    let hScale = visibleRectSize.width / imageSize.width
    let vScale = visibleRectSize.height / imageSize.height
    let scale = min(maxZoomScale, max(minZoomScale, min(hScale, vScale)))
    scrollView.setZoomScale(scale, animated: false)
    scrollView.layoutIfNeeded()
    let newContentSize = scrollView.contentSize
    let x = (newContentSize.width - visibleRectSize.width) / 2
    let y = (newContentSize.height - visibleRectSize.height) / 2
    scrollView.setContentOffset(CGPoint(x: x, y: y), animated: false)
}
}
extension SingleImageViewController: UIScrollViewDelegate {
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }
}
