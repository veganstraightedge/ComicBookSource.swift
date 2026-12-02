//
// Credentials.swift
// ComicBookSource
//

import Foundation

extension ComicBookSource {
  /// What a `Source` needs a person to type in before it can be used, such as an API key.
  ///
  /// An app draws a settings form from `fields`, and hands what's typed in to the source's own
  /// initializer.
  public enum Credentials: Equatable, Hashable, Sendable, CaseIterable {
    /// The source needs nothing typed in.
    case notRequired
    /// The source needs an API key.
    case apiKey
    /// The source needs a username and a password.
    case usernameAndPassword
    /// The source needs a token, such as a personal access token.
    case token

    /// The fields to type these credentials into, in the order to show them.
    public var fields: [CredentialField] {
      switch self {
      case .notRequired:
        []
      case .apiKey:
        [CredentialField(id: "api_key", label: "API key", isSecret: true)]
      case .usernameAndPassword:
        [
          CredentialField(id: "username", label: "Username", isSecret: false),
          CredentialField(id: "password", label: "Password", isSecret: true),
        ]
      case .token:
        [CredentialField(id: "token", label: "Token", isSecret: true)]
      }
    }
  }
}
