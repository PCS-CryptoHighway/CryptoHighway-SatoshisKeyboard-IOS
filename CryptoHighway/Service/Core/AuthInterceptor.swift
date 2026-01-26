import Alamofire
import FirebaseAuth // Firebase Auth'u import etmeyi unutma
import Foundation

final class AuthInterceptor: RequestInterceptor {

    // MARK: - 1. ADAPT (İstekten Önce Çalışır)
    func adapt(_ urlRequest: URLRequest, for session: Session, completion: @escaping (Result<URLRequest, Error>) -> Void) {
        
        // 1. Şu an giriş yapmış kullanıcı var mı?
        guard let user = Auth.auth().currentUser else {
            // Kullanıcı yoksa token eklemeden isteği olduğu gibi yolla (Belki Login isteğidir)
            completion(.success(urlRequest))
            return
        }

        // 2. Firebase'den token iste (forceRefresh: false yapıyoruz ki sürekli internete çıkmasın, cache kullansın)
        user.getIDTokenForcingRefresh(false) { token, error in
            
            // Hata varsa
            if let error = error {
                completion(.failure(error))
                return
            }
            
            // Token geldiyse header'a ekle
            if let token = token {
                var request = urlRequest
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
                request.setValue("application/json", forHTTPHeaderField: "Accept") // İsteğe göre ekle
                
                completion(.success(request))
            } else {
                // Token yoksa (çok düşük ihtimal ama) yine de isteği devam ettir
                completion(.success(urlRequest))
            }
        }
    }

    // MARK: - 2. RETRY (Hata Olursa Çalışır)
    // Eğer sunucu "401 Unauthorized" dönerse, demek ki token'ın süresi dolmuş ama bizim haberimiz yok.
    // Burada token'ı zorla yenileyip (Force Refresh) isteği tekrar deniyoruz.
    func retry(_ request: Request, for session: Session, dueTo error: Error, completion: @escaping (RetryResult) -> Void) {
        
        guard let response = request.task?.response as? HTTPURLResponse, response.statusCode == 401 else {
            // Hata 401 değilse tekrar deneme, hata verip bitir.
            completion(.doNotRetry)
            return
        }

        // 401 aldık, kullanıcı var mı bakalım
        guard let user = Auth.auth().currentUser else {
            completion(.doNotRetry)
            return
        }
        
        // ZORLA yenileme yapıyoruz (true)
        user.getIDTokenForcingRefresh(true) { token, error in
            if let token = token, error == nil {
                // Yeni token aldık, Alamofire'a "Tekrar dene" diyoruz.
                // Not: Alamofire tekrar denerken yukarıdaki 'adapt' fonksiyonunu tekrar çalıştıracak
                // ve yeni token'ı oradan alıp ekleyecek.
                completion(.retry)
            } else {
                // Yenileyemedik, demek ki oturum tamamen düşmüş.
                completion(.doNotRetry)
            }
        }
    }
}
