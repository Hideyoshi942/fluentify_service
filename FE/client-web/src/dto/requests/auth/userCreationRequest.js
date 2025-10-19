export class UserCreationRequest {
    constructor(username, email, password, country) {
        this.username = username;
        this.email = email;
        this.password = password;
        this.country = country;
    }
}   