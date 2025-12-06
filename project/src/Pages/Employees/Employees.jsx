"use client";

import { useState, useEffect } from "react";
import {
  DollarSign,
  User,
  AlertTriangle,
  Loader2,
} from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Label } from "@/components/ui/label";
import { employeeAPI } from "@/services/api";

export default function EmployeesDashboard() {
  const [employees, setEmployees] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [pagination, setPagination] = useState({
    page: 1,
    page_size: 20,
    total: 0,
  });
  const [search, setSearch] = useState("");
  const [stats, setStats] = useState({
    totalEmployees: 0,
    totalSalary: 0,
    warnings: 0,
  });

  // Fetch employees
  const fetchEmployees = async () => {
    try {
      setLoading(true);
      setError(null);
      
      const response = await employeeAPI.getList({
        page: pagination.page,
        page_size: pagination.page_size,
        search: search || undefined,
        status: 'ACTIVE',
      });
      
      setEmployees(response.items || []);
      setPagination(prev => ({
        ...prev,
        total: response.total || 0,
      }));
      
      // Calculate stats
      setStats({
        totalEmployees: response.total || 0,
        totalSalary: response.items.reduce((sum, emp) => sum + (emp.current_salary || 0), 0),
        warnings: 0,
      });
    } catch (err) {
      console.error("Error fetching employees:", err);
      setError(err.response?.data?.detail || "Failed to load employees");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchEmployees();
  }, [pagination.page, search]);

  const handleSearch = (e) => {
    e.preventDefault();
    setPagination(prev => ({ ...prev, page: 1 }));
    fetchEmployees();
  };

  const formatDate = (dateString) => {
    if (!dateString) return "N/A";
    return new Date(dateString).toLocaleDateString('en-GB');
  };

  const formatCurrency = (amount) => {
    if (!amount) return "$0";
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
    }).format(amount);
  };

  return (
    <>
          <h1 className="text-2xl font-semibold">List employees</h1>
          
          {error && (
            <div className="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded">
              {error}
            </div>
          )}
          
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
            <Card>
              <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                <User className="h-12 w-12 text-muted-foreground" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold text-card-foreground">
                  {loading ? <Loader2 className="animate-spin h-8 w-8" /> : stats.totalEmployees}
                </div>
                <p className="text-xs text-muted-foreground">Total Employees</p>
              </CardContent>
            </Card>
            <Card>
              <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                <DollarSign className="h-12 w-12 text-muted-foreground" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold" style={{ color: 'rgb(122, 190, 98)' }}>
                  {loading ? <Loader2 className="animate-spin h-8 w-8" /> : formatCurrency(stats.totalSalary)}
                </div>
                <p className="text-xs text-muted-foreground">Total Salaries</p>
              </CardContent>
            </Card>
            <Card>
              <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
                <AlertTriangle className="h-12 w-12 text-muted-foreground" />
              </CardHeader>
              <CardContent>
                <div className="text-2xl font-bold text-card-foreground">{stats.warnings}</div>
                <p className="text-xs text-muted-foreground">Total warning</p>
              </CardContent>
            </Card>
          </div>
          
          {/* Search Bar */}
          <div className="flex gap-2">
            <Input 
              placeholder="Search by name, email, or employee code..." 
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              onKeyPress={(e) => e.key === 'Enter' && handleSearch(e)}
              className="max-w-md"
            />
            <Button onClick={handleSearch}>Search</Button>
            <Button variant="outline" onClick={() => { setSearch(""); fetchEmployees(); }}>Clear</Button>
          </div>
          
          <div className="rounded-md border bg-background">
            <div className="overflow-x-auto">
                <Table>
                    <TableHeader>
                        <TableRow>
                            <TableHead className="text-center">ID</TableHead>
                            <TableHead className="text-center">First Name</TableHead>
                            <TableHead className="text-center">Last Name</TableHead>
                            <TableHead className="text-center">Date of Birth</TableHead>
                            <TableHead className="text-center">Email</TableHead>
                            <TableHead className="text-center">Department</TableHead>
                            <TableHead className="text-center">Phone Number</TableHead>
                            <TableHead className="text-left">Gender</TableHead>
                            <TableHead className="text-center">Start Date</TableHead>
                        </TableRow>
                    </TableHeader>
                    <TableBody>
                        {loading ? (
                          <TableRow>
                            <TableCell colSpan={9} className="text-center py-8">
                              <Loader2 className="animate-spin h-8 w-8 mx-auto" />
                              <p className="mt-2">Loading employees...</p>
                            </TableCell>
                          </TableRow>
                        ) : employees.length === 0 ? (
                          <TableRow>
                            <TableCell colSpan={9} className="text-center py-8">
                              No employees found
                            </TableCell>
                          </TableRow>
                        ) : (
                          employees.map((employee) => (
                            <TableRow key={employee.employee_id}>
                                <TableCell className="text-center font-medium">{employee.employee_code}</TableCell>
                                <TableCell className="text-center">{employee.first_name || 'N/A'}</TableCell>
                                <TableCell className="text-center">{employee.last_name || 'N/A'}</TableCell>
                                <TableCell className="text-center">{formatDate(employee.date_of_birth)}</TableCell>
                                <TableCell className="text-center">{employee.email || 'N/A'}</TableCell>
                                <TableCell className="text-center">{employee.department || 'N/A'}</TableCell>
                                <TableCell className="text-center">{employee.phone || 'N/A'}</TableCell>
                                <TableCell className="text-left">{employee.gender || 'N/A'}</TableCell>
                                <TableCell className="text-center">{formatDate(employee.hire_date)}</TableCell>
                            </TableRow>
                          ))
                        )}
                    </TableBody>
                </Table>
            </div>
            <div className="flex items-center justify-between p-4">
              <div className="text-sm text-muted-foreground">
                Showing {((pagination.page - 1) * pagination.page_size) + 1} to {Math.min(pagination.page * pagination.page_size, pagination.total)} of {pagination.total} employees
              </div>
              <div className="flex items-center space-x-2">
                <Button 
                  variant="outline" 
                  size="sm" 
                  disabled={pagination.page === 1}
                  onClick={() => setPagination(prev => ({ ...prev, page: prev.page - 1 }))}
                >
                  Previous
                </Button>
                <span className="text-sm">
                  Page {pagination.page} of {Math.ceil(pagination.total / pagination.page_size) || 1}
                </span>
                <Button 
                  variant="outline" 
                  size="sm" 
                  disabled={pagination.page >= Math.ceil(pagination.total / pagination.page_size)}
                  onClick={() => setPagination(prev => ({ ...prev, page: prev.page + 1 }))}
                >
                  Next
                </Button>
              </div>
            </div>
          </div>
          <div className="space-y-4">
            <h2 className="text-center text-2xl font-medium">Form information employees</h2>
            <div className="rounded-lg border bg-background p-5">
              <div className="grid grid-cols-1 gap-x-16 gap-y-4 md:grid-cols-2">
                <div className="flex items-center gap-4">
                  <Label htmlFor="firstName" className="w-32 text-xl font-medium">First Name</Label>
                  <Input id="firstName" placeholder="First Name" className="h-10 text-lg" />
                </div>
                <div className="flex items-center gap-4">
                  <Label htmlFor="lastName" className="w-32 text-xl font-medium">Last Name</Label>
                  <Input id="lastName" placeholder="Last Name" className="h-10 text-lg" />
                </div>
                <div className="flex items-center gap-4">
                  <Label htmlFor="phone" className="w-32 text-xl font-medium">Phone</Label>
                  <Input id="phone" placeholder="Phone" className="h-10 text-lg" />
                </div>
                <div className="flex items-center gap-4">
                  <Label htmlFor="email" className="w-32 text-xl font-medium">Email</Label>
                  <Input id="email" type="email" placeholder="Email" className="h-10 text-lg" />
                </div>
                <div className="flex items-center gap-4">
                  <Label htmlFor="dob" className="w-32 text-xl font-medium">Date of Birth</Label>
                  <Input id="dob" placeholder="Date of Birth" className="h-10 text-lg" />
                </div>
                <div className="flex items-center gap-4">
                  <Label htmlFor="department" className="w-32 text-xl font-medium">Department</Label>
                  <Input id="department" placeholder="Department" className="h-10 text-lg" />
                </div>
                <div className="flex items-center gap-4">
                  <Label htmlFor="gender" className="w-32 text-xl font-medium">Gender</Label>
                  <Input id="gender" placeholder="Male" className="h-10 text-lg" />
                </div>
                <div className="flex items-center gap-4">
                  <Label htmlFor="startDate" className="w-32 text-xl font-medium">Start Date</Label>
                  <Input id="startDate" placeholder="Start Date" className="h-10 text-lg" />
                </div>
              </div>
              <div className="mt-6 flex items-center justify-end gap-4">
                <Button variant="destructive" className="h-10 text-lg">Delete</Button>
                <div className="flex items-center gap-4">
                    <Button variant="secondary" className="h-10 text-lg">Create new</Button>
                    <Button className="h-10 text-lg">Update</Button>
                </div>
              </div>
            </div>
          </div>
    </>
  );
}
