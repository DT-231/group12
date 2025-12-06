/**
 * API Service - Axios configuration and API methods
 */
import axios from 'axios';

const API_BASE_URL = import.meta.env.VITE_API_URL || 'http://localhost:8000/api/v1';

// Create axios instance
const apiClient = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Request interceptor - no auth required
apiClient.interceptors.request.use(
  (config) => {
    // Authentication disabled - all endpoints are public
    return config;
  },
  (error) => Promise.reject(error)
);

// Response interceptor - handle errors
apiClient.interceptors.response.use(
  (response) => response,
  (error) => {
    // No authentication redirect - all endpoints are public
    console.error('API Error:', error);
    return Promise.reject(error);
  }
);

// ==================== Authentication ====================
export const authAPI = {
  login: async (username, password) => {
    const formData = new URLSearchParams();
    formData.append('username', username);
    formData.append('password', password);
    
    const response = await apiClient.post('/auth/login', formData, {
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    });
    
    // Save token and user info
    localStorage.setItem('access_token', response.data.access_token);
    localStorage.setItem('user_info', JSON.stringify(response.data.user_info));
    
    return response.data;
  },
  
  loginJSON: async (username, password) => {
    const response = await apiClient.post('/auth/login/json', {
      username,
      password,
    });
    
    localStorage.setItem('access_token', response.data.access_token);
    localStorage.setItem('user_info', JSON.stringify(response.data.user_info));
    
    return response.data;
  },
  
  logout: () => {
    localStorage.removeItem('access_token');
    localStorage.removeItem('user_info');
    window.location.href = '/login';
  },
  
  getCurrentUser: () => {
    const userInfo = localStorage.getItem('user_info');
    return userInfo ? JSON.parse(userInfo) : null;
  },
  
  isAuthenticated: () => {
    return !!localStorage.getItem('access_token');
  },
};

// ==================== Dashboard ====================
export const dashboardAPI = {
  getSummary: async (filters = {}) => {
    const params = new URLSearchParams();
    if (filters.date_from) params.append('date_from', filters.date_from);
    if (filters.date_to) params.append('date_to', filters.date_to);
    if (filters.dept_ids) filters.dept_ids.forEach(id => params.append('dept_ids', id));
    if (filters.employment_type) params.append('employment_type', filters.employment_type);
    
    const response = await apiClient.get(`/dashboard/summary?${params.toString()}`);
    return response.data;
  },
  
  getEarnings: async (dateFrom, dateTo) => {
    const params = new URLSearchParams();
    if (dateFrom) params.append('date_from', dateFrom);
    if (dateTo) params.append('date_to', dateTo);
    
    const response = await apiClient.get(`/dashboard/earnings?${params.toString()}`);
    return response.data;
  },
  
  getVacations: async () => {
    const response = await apiClient.get('/dashboard/vacations');
    return response.data;
  },
  
  getBenefits: async () => {
    const response = await apiClient.get('/dashboard/benefits');
    return response.data;
  },
};

// ==================== Employees ====================
export const employeeAPI = {
  getList: async (params = {}) => {
    const queryParams = new URLSearchParams();
    if (params.page) queryParams.append('page', params.page);
    if (params.page_size) queryParams.append('page_size', params.page_size);
    if (params.search) queryParams.append('search', params.search);
    if (params.department) queryParams.append('department', params.department);
    if (params.status) queryParams.append('status', params.status);
    
    const response = await apiClient.get(`/employees?${queryParams.toString()}`);
    return response.data;
  },
  
  getDetail: async (employeeId) => {
    const response = await apiClient.get(`/employees/${employeeId}`);
    return response.data;
  },
  
  getPayruns: async (employeeId) => {
    const response = await apiClient.get(`/employees/${employeeId}/payruns`);
    return response.data;
  },
  
  getCompensation: async (employeeId) => {
    const response = await apiClient.get(`/employees/${employeeId}/compensation`);
    return response.data;
  },
};

// ==================== Alerts ====================
export const alertAPI = {
  getAll: async (isActive = null) => {
    const params = new URLSearchParams();
    if (isActive !== null) params.append('is_active', isActive);
    
    const response = await apiClient.get(`/alerts?${params.toString()}`);
    return response.data;
  },
  
  create: async (alertData) => {
    const response = await apiClient.post('/alerts', alertData);
    return response.data;
  },
  
  update: async (ruleId, alertData) => {
    const response = await apiClient.put(`/alerts/${ruleId}`, alertData);
    return response.data;
  },
  
  delete: async (ruleId) => {
    const response = await apiClient.delete(`/alerts/${ruleId}`);
    return response.data;
  },
  
  test: async (ruleId) => {
    const response = await apiClient.post(`/alerts/${ruleId}/test`);
    return response.data;
  },
};

// ==================== Sync & Admin ====================
export const syncAPI = {
  getStatus: async () => {
    const response = await apiClient.get('/sync/status');
    return response.data;
  },
  
  runSync: async () => {
    const response = await apiClient.post('/sync/run');
    return response.data;
  },
  
  runSyncBackground: async () => {
    const response = await apiClient.post('/sync/run-background');
    return response.data;
  },
};

export default apiClient;
