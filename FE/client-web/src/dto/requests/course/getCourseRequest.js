export class GetCourseRequest {
    constructor(keyword = '', pageNum = 0, pageSize = 10, sortField = 'created_at') {
        this.keyword = keyword;
        this.pageNum = pageNum;
        this.pageSize = pageSize;
        this.sortField = sortField;
    }

    toQueryParams() {
        const params = {};
        
        if (this.keyword) {
            params.keyword = this.keyword;
        }
        
        if (this.pageNum !== undefined) {
            params.pageNum = this.pageNum;
        }
        
        if (this.pageSize !== undefined) {
            params.pageSize = this.pageSize;
        }
        
        if (this.sortField) {
            params.sortField = this.sortField;
        }
        
        return params;
    }
}
