import SwiftUI

struct LoginView: View {
    /// The one thing this screen cannot decide for itself: what happens after
    /// a successful login. The owner of the app's root state supplies it.
    let onLoginSuccess: () -> Void

    @State private var viewModel = LoginVM()
    @FocusState private var focusedField: Field?

    private enum Field: Hashable {
        case name, email, password
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                form
                    // Filling the viewport keeps the form centred, which is
                    // how this screen has always looked in portrait. When the
                    // form is taller than the viewport instead — landscape, or
                    // the keyboard covering half the screen — the minimum does
                    // nothing and the content scrolls rather than being
                    // squashed or clipped.
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
                    // Tap anywhere off the fields to dismiss the keyboard.
                    .contentShape(.rect)
                    .onTapGesture { focusedField = nil }
            }
            // No rubber-banding on a screen that already fits.
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        .background(Color(.systemBackground))
        .navigationTitle("Login")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var form: some View {
        VStack(spacing: 0) {
            signInText

            field(error: viewModel.nameError) {
                nameField
            }
            .padding(.top, 24)

            field(error: viewModel.emailError) {
               emailField
            }
            .padding(.top, 16)

            field(error: viewModel.passwordError) {
                passwordField
            }
            .padding(.top, 16)

            Button(action: submit) {
                loginButtonText
            }
            .padding(.top, 24)

            skipButton
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 24)
        // A text field stretched across a landscape screen is 900pt of empty
        // box. The cap is wider than any iPhone in portrait, so it changes
        // nothing there and only takes effect once the screen is wide.
        .frame(maxWidth: 420)
    }

    /// A text field with its error message underneath. The red border and the
    /// message appear together, so they are built in one place.
    private func field<Content: View>(error: String?, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            content()
                .padding(.horizontal, 12)
                .frame(height: 48)
                .background(Color(.secondarySystemBackground), in: .rect(cornerRadius: 8))
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(error == nil ? Color(.separator) : .red, lineWidth: 1)
                }

            if let error {
                Text(error)
                    .font(.system(size: 12))
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
    
    var signInText: some View {
        Text("Sign In")
            .font(.system(size: 32, weight: .bold))
            .frame(maxWidth: .infinity)
    }
    
    var nameField: some View {
        TextField("Name", text: $viewModel.name)
            .textContentType(.name)
            .submitLabel(.next)
            .focused($focusedField, equals: .name)
            .onSubmit { focusedField = .email }
    }
    
    var emailField: some View {
        TextField("Email", text: $viewModel.email)
            .textContentType(.emailAddress)
            .keyboardType(.emailAddress)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.next)
            .focused($focusedField, equals: .email)
            .onSubmit { focusedField = .password }
    }
    
    var passwordField: some View {
        SecureField("Password", text: $viewModel.password)
            .textContentType(.password)
            .submitLabel(.done)
            .focused($focusedField, equals: .password)
            .onSubmit(submit)
    }
    
    var loginButtonText: some View {
        Text("Login")
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Color.accentColor, in: .rect(cornerRadius: 8))
    }
    
    /// Skipping enters the app exactly the way a successful login does: it
    /// reports back so the tab bar becomes the stack's ROOT.
    ///
    /// It must not be a `NavigationLink(destination:)`. That pushes the tab
    /// bar onto this stack, and a `navigationDestination(for:)` declared
    /// inside a view pushed that way is never registered — which silently
    /// breaks every link on the Home screen.
    var skipButton: some View {
        Button(action: onLoginSuccess) {
            Text("Skip")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(.primary)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(Color.clear, in: .rect(cornerRadius: 8))
        }
    }

    private func submit() {
        focusedField = nil
        if viewModel.login() {
            onLoginSuccess()
        }
    }
}

#Preview {
    NavigationStack {
        LoginView(onLoginSuccess: {})
    }
}
