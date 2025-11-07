const API_BASE_URL = import.meta.env.VITE_API_BASE_URL || 'http://localhost:3000/api';

interface ApiResponse<T> {
  data: T;
  error?: string;
}

export class ApiService {
  private async request<T>(
    endpoint: string,
    options: RequestInit = {}
  ): Promise<ApiResponse<T>> {
    try {
      const response = await fetch(`${API_BASE_URL}${endpoint}`, {
        ...options,
        credentials: 'include',
        headers: {
          'Content-Type': 'application/json',
          ...options.headers,
        },
      });

      if (!response.ok) {
        let errorData;
        try {
          errorData = await response.json();
        } catch {
          errorData = { error: response.statusText };
        }
        return { data: null as T, error: errorData.error || errorData.message || `HTTP error! status: ${response.status}` };
      }

      const data = await response.json();
      return { data };
    } catch (error) {
      return { data: null as T, error: error instanceof Error ? error.message : 'Unknown error' };
    }
  }

  // Roles
  async getRoles() {
    return this.request<any[]>('/roles');
  }

  async getRole(id: number) {
    return this.request<any>(`/roles/${id}`);
  }

  async createRole(data: { name: string }) {
    return this.request<any>('/roles', {
      method: 'POST',
      body: JSON.stringify({ role: data }),
    });
  }

  async updateRole(id: number, data: { name: string }) {
    return this.request<any>(`/roles/${id}`, {
      method: 'PATCH',
      body: JSON.stringify({ role: data }),
    });
  }

  async deleteRole(id: number) {
    return this.request<void>(`/roles/${id}`, {
      method: 'DELETE',
    });
  }

  // Locations
  async getLocations() {
    return this.request<any[]>('/locations');
  }

  async getLocation(id: number) {
    return this.request<any>(`/locations/${id}`);
  }

  async createLocation(data: { name: string; address: string }) {
    return this.request<any>('/locations', {
      method: 'POST',
      body: JSON.stringify({ location: data }),
    });
  }

  async updateLocation(id: number, data: { name: string; address: string }) {
    return this.request<any>(`/locations/${id}`, {
      method: 'PATCH',
      body: JSON.stringify({ location: data }),
    });
  }

  async deleteLocation(id: number) {
    return this.request<void>(`/locations/${id}`, {
      method: 'DELETE',
    });
  }

  // Users
  async getUsers() {
    return this.request<any[]>('/users');
  }

  async getUser(id: number) {
    return this.request<any>(`/users/${id}`);
  }

  async createUser(data: { name: string; email: string; role_id: number }) {
    return this.request<any>('/users', {
      method: 'POST',
      body: JSON.stringify({ user: data }),
    });
  }

  async updateUser(id: number, data: { name?: string; email?: string; role_id?: number }) {
    return this.request<any>(`/users/${id}`, {
      method: 'PATCH',
      body: JSON.stringify({ user: data }),
    });
  }

  async deleteUser(id: number) {
    return this.request<void>(`/users/${id}`, {
      method: 'DELETE',
    });
  }

  // Shifts
  async getShifts() {
    return this.request<any[]>('/shifts');
  }

  async getShift(id: number) {
    return this.request<any>(`/shifts/${id}`);
  }

  async createShift(data: { start_time: string; end_time: string; location_id: number }) {
    return this.request<any>('/shifts', {
      method: 'POST',
      body: JSON.stringify({ shift: data }),
    });
  }

  async updateShift(id: number, data: { start_time?: string; end_time?: string; location_id?: number }) {
    return this.request<any>(`/shifts/${id}`, {
      method: 'PATCH',
      body: JSON.stringify({ shift: data }),
    });
  }

  async deleteShift(id: number) {
    return this.request<void>(`/shifts/${id}`, {
      method: 'DELETE',
    });
  }

  // Auth
  async login(email: string, password: string) {
    return this.request<any>('/users/sign_in', {
      method: 'POST',
      body: JSON.stringify({ user: { email, password } }),
    });
  }

  async logout() {
    return this.request<void>('/users/sign_out', {
      method: 'DELETE',
    });
  }

  async getCurrentUser() {
    return this.request<any>('/users/me');
  }

  // Assignments
  async getAssignments() {
    return this.request<any[]>('/assignments');
  }

  async getAssignment(id: number) {
    return this.request<any>(`/assignments/${id}`);
  }

  async createAssignment(data: { user_id: number; shift_id: number; status?: string }) {
    return this.request<any>('/assignments', {
      method: 'POST',
      body: JSON.stringify({ assignment: data }),
    });
  }

  async updateAssignment(id: number, data: { user_id?: number; shift_id?: number; status?: string }) {
    return this.request<any>(`/assignments/${id}`, {
      method: 'PATCH',
      body: JSON.stringify({ assignment: data }),
    });
  }

  async deleteAssignment(id: number) {
    return this.request<void>(`/assignments/${id}`, {
      method: 'DELETE',
    });
  }
}

export const apiService = new ApiService();
export default apiService;

