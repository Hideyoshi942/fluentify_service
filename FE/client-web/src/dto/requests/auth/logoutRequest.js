import { getToken } from "../../../stores/localStorage";

export class LogoutRequest {
    constructor() {
        this.token = getToken();
    }
}