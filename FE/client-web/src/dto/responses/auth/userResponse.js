export class UserResponse {
    constructor(id, username, email, emailVerified, noPassword, role) {
        this.id = id;
        this.username = username;
        this.email = email;
        this.emailVerified = emailVerified;
        this.noPassword = noPassword;
        this.role = role;
    }
}