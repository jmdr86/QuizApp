import Foundation

enum QuizzesModelError: Error, LocalizedError {
    case internalError(msg: String)
    case corruptedDataError
    case modelError(msg: String)
    case unknownError

    var errorDescription: String? {
        switch self {
        case .internalError(let msg):
            return "Error interno: \(msg)"
        case .corruptedDataError:
            return "Los datos recibidos del servidor están corruptos."
        case .modelError(let msg):
            return "Error del modelo: \(msg)"
        case .unknownError:
            return "Se ha producido un error desconocido."
        }
    }
}
