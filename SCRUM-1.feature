```gherkin
Feature: User Authentication and Login System
  Scenario Outline: Valid Web Login
    Given the browser is "Chrome on Windows 10"
    When the user navigates to "https://app.example.com/login"
    And enters the username "<username>"
    And enters the password "<password>"
    When the user clicks the login button
    Then the user should be redirected to the dashboard/home

    Examples: ValidWebLogin
      | username              | password        |
      | user.active@example.com | CorrectPass123! |

  Scenario Outline: Valid Mobile App Login
    Given the mobile app "App v2.3" is installed on "iOS 16"
    When the user launches the app and navigates to the login screen
    And enters the username "<username>"
    And enters the password "<password>"
    When the user taps the login button
    Then the user should be granted access to the app dashboard

    Examples: ValidMobileLogin
      | username              | password         |
      | user.mobile@example.com | MobilePass#456 |

  Scenario: Password Reset Workflow
    Given the user accesses the reset password page "https://app.example.com/reset"
    When the user requests a reset for "<email>"
    Then a password reset email is triggered
    And the user sets a new password "<new-password>"
    When the user navigates to the login page "https://app.example.com/login"
    And enters the username "<email>"
    And enters the new password "<new-password>"
    And logs in
    Then the user should be redirected to the dashboard with a new session

    Examples: PasswordReset
      | email             | new-password  |
      | user.reset@example.com | NewPass2026! |

  Scenario: Case-Sensitive Credential Match
    Given the user navigates to the login page "https://app.example.com/login"
    When the user enters the exact case username "<case-sensitive-username>"
    And enters the exact case password "<case-sensitive-password>"
    And clicks login
    Then authentication succeeds only with exact case-sensitive credentials
    And the user is redirected to the authenticated area

    Examples: CaseSensitiveCredentials
      | case-sensitive-username   | case-sensitive-password      |
      | Exact.CaseUser@example.com | CaseSensitivePassA          |

  Scenario: Logout Then Login Again
    Given the user "<sessioned-user>" logs in with "<initial-password>"
    When the user clicks the logout button
    Then the user is redirected to a public page
    When the user navigates to the login page "https://app.example.com/login"
    And enters credentials "<sessioned-user>" / "<initial-password>"
    And logs in
    Then a new session should be created

    Examples: LogoutScenario
      | sessioned-user        | initial-password   |
      | user.session@example.com | SessionPass1!     |

  Scenario: Password With Permitted Special Characters
    Given the user navigates to the login page "https://app.example.com/login"
    When the user enters the username "<special-char-email>"
    And enters the password "<special-char-password>"
    And clicks login
    Then the user should be authenticated successfully
    And the dashboard loads without errors

    Examples: SpecialCharacters
      | special-char-email         | special-char-password |
      | special.char.user@example.com | P@$$w0rd!#%&         |

  Scenario: Registered User with Wrong Password
    Given the user navigates to the login page
    When the user enters the registered username "<registered-username>"
    And enters an incorrect password "<wrong-password>"
    And clicks login
    Then authentication should be rejected
    And an error message should display "Invalid credentials" or similar

    Examples: WrongPassword
      | registered-username   | wrong-password |
      | reg.user@example.com  | WrongPass999   |

  Scenario: Unregistered User Login Attempt
    Given the user navigates to the login page
    When the user enters an unregistered username "<unregistered-email>"
    And enters a password "<any-password>"
    And attempts login
    Then authentication should be rejected
    And "User not found" or "Invalid credentials" should display
    And no session should be created

    Examples: UnregisteredUser
      | unregistered-email     | any-password  |
      | no.such.user@example.com | AnyPass123   |

  Scenario: Inactive Registered User Login
    Given the user navigates to the login page
    When the user enters an inactive username "<inactive-username>"
    And enters a correct password "<inactive-password>"
    And clicks login
    Then authentication should be rejected
    And an error message should indicate the account is "Inactive" or similar

    Examples: InactiveUser
      | inactive-username     | inactive-password |
      | inactive.user@example.com | InactivePass!23 |

  Scenario Outline: Empty or Blank Fields Validation
    Given the user is on the login page
    When the user leaves username blank and enters password "<password>"
    Then the system should validate the username field
    And display a missing username validation error

    Examples: BlankUsername
      | password        |
      | SomePass1       |

    Given the user enters the username "<username>" and leaves password blank
    When the user clicks login
    Then the system should validate the password field
    And display a missing password validation error

    Examples: BlankPassword
      | username        |
      | user.blank@example.com |

  Scenario Outline: Input Attack Payloads (SQLi/XSS)
    Given the user navigates to the login page
    When the user enters an SQLi payload in username "<sql-payload>"
    And enters an XSS payload in password "<xss-payload>"
    And clicks login
    Then authentication should be rejected
    And the system should show a generic error without executing payloads or revealing internal details

    Examples: AttackPayloads
      | sql-payload                  | xss-payload                |
      | "' OR '1'='1';--"            | "<script>alert(1)</script>" |

  Scenario Outline: Credentials Exceeding Maximum Length
    Given the user navigates to the login page
    When the user enters a username exceeding maximum length "<max-length-username>"
    And enters a password exceeding maximum length "<max-length-password>"
    And clicks login
    Then a validation error should return for oversized inputs
    And the login should be rejected
    And the system should remain stable

    Examples: MaxLengthCredentials
      | max-length-username     | max-length-password |
      | 300-char-username@domain.com | 1001-charnon-delimiters-password! |

  Scenario Outline: Leading/Trailing Whitespace Handling
    Given the user enters username "<whitespace-username>" and password "<whitespace-password>"
    And submits the login form
    Then the system should trim or validate credentials
    And authentication outcome should match documented policy

    Examples: WhitespaceHandling
      | whitespace-username     | whitespace-password  |
      | " user.trim@example.com " | "TrimPass123 "      |

  Scenario Outline: Boundary-Length Inputs Validation
    Given the user enters a username at maximum length "<max-length-username>"
    And enters a password at maximum length "<max-length-password>"
    And submits the login form
    Then the system should accept these credentials
    Or show a validation error if truncated

    Examples: MaxBoundaryCredentials
      | max-length-username     | max-length-password |
      | [128 a-z chars]@domain.com | [128 a-z chars]     |

    Given the user enters a username one character over maximum length "<exceed-max-username>"
    And enters a password one character over maximum length "<exceed-max-password>"
    And submits the login form
    Then the system should reject credentials with validation error
    And no session should be created

    Examples: JustOverMaxLength
      | exceed-max-username     | exceed-max-password |
      | 129-chars@domain.com     | 129-chars-password! |

  Scenario Outline: Unicode and Emoji in Credentials
    Given the user navigates to the login page
    When the user enters "<unicode-username>" as the username
    And enters a password with emoji "<emoji-password>"
    And clicks login
    Then the system should either authenticate if linked or reject
    And no system errors or exceptions should occur

    Examples: UnicodeEmojiCredentials
      | unicode-username         | emoji-password  |
      | 用户@example.com          | Pass🔒2026      |

  Scenario: Multiple Rapid Failed Login Attempts
    Given the user accesses the login page repeatedly
    When the user enters valid username "<valid-username>" and invalid passwords "<failed-password>"
    And retries login 6 times rapidly
    Then the system should deny access on threshold attempts
    When the user attempts login immediately after
    Then the system should block or delay the login attempt
    When the cooldown period expires
    And the user enters valid credentials
    Then normal login should be allowed

    Examples: RapidFailedAttempts
      | valid-username   | failed-password   |
      | valid.user@example.com | Wrong1,Wrong2,Wrong3,Wrong4,Wrong5,Wrong6 |
      | WebPass1!        |                   |

  Scenario: Simultaneous Logins From Two Devices
    Given a user logs in to the web interface with "<credentials>"
    When another session attempts login from mobile with same credentials
    Then both sessions should authenticate independently
    And dashboard access should be granted from both devices
    And no cross-session data leakage should occur
    If the system enforces single-session policy
    Then the second session should be rejected

    Examples: SimultaneousLogin
      | credentials       |
      | web.user@example.com / WebPass1! |

  Scenario: Intermittent Network Disruption During Authentication
    Given the user enters valid credentials "<network-username>" and "<network-password>"
    When the login request is interrupted by a network drop
    Then the client should display a timeout or network error
    When the network is restored
    And the user retries login
    Then the login should succeed with existing or new valid credentials
    And no invalid session should be created

    Examples: NetworkDisruption
      | network-username     | network-password |
      | net.user@example.com  | NetPass!23       |
```

This Gherkin structure preserves the logical flow, organizational clarity, and technical details of each test case while adhering to Gherkin syntax and readability standards.
