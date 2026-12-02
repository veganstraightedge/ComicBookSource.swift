import Foundation
import Testing

@testable import ComicBookSource

@Suite struct CredentialsTests {
  @Test func notRequiredHasNoFields() {
    #expect(ComicBookSource.Credentials.notRequired.fields.isEmpty)
  }

  @Test func anAPIKeyIsOneSecretField() {
    #expect(
      ComicBookSource.Credentials.apiKey.fields == [
        ComicBookSource.CredentialField(id: "api_key", label: "API key", isSecret: true)
      ]
    )
  }

  @Test func aUsernameAndPasswordAreTwoFieldsAndOnlyThePasswordIsSecret() {
    #expect(
      ComicBookSource.Credentials.usernameAndPassword.fields == [
        ComicBookSource.CredentialField(id: "username", label: "Username", isSecret: false),
        ComicBookSource.CredentialField(id: "password", label: "Password", isSecret: true),
      ]
    )
  }

  @Test func aTokenIsOneSecretField() {
    #expect(
      ComicBookSource.Credentials.token.fields == [
        ComicBookSource.CredentialField(id: "token", label: "Token", isSecret: true)
      ]
    )
  }
}
