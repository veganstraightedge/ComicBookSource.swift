//
// CredentialField.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// One thing a person types in so a `Source` can sign in, such as a password.
  ///
  /// An app draws one text field for each, hiding what's typed in a secret one, and keeps the
  /// secret ones somewhere safe, such as the keychain.
  public struct CredentialField: Equatable, Hashable, Sendable, Identifiable {
    /// The field's ID, such as "api_key", to keep its value under.
    public let id: String
    /// The field's label, such as "API key".
    public let label: String
    /// Whether what's typed in is a secret, to hide on screen and keep safe.
    public let isSecret: Bool

    public init(id: String, label: String, isSecret: Bool) {
      self.id = id
      self.label = label
      self.isSecret = isSecret
    }
  }
}
