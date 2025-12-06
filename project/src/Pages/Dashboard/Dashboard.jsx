/**
 * CEO Dashboard Page
 * Main overview page with KPIs, charts, and insights
 */
"use client";

import { useState, useEffect } from "react";
import {
  DollarSign,
  Users,
  TrendingUp,
  Gift,
  Calendar,
  Loader2,
} from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { dashboardAPI, alertAPI } from "@/services/api";
import {
  LineChart,
  Line,
  BarChart,
  Bar,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  Legend,
  ResponsiveContainer,
} from "recharts";

export default function CEODashboard() {
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [summary, setSummary] = useState({
    totals: {
      total_payroll_ytd: 0,
      active_headcount: 0,
      avg_compensation: 0,
      benefits_cost_ytd: 0,
    },
    timeseries: [],
    breakdowns: {},
  });
  const [dateRange, setDateRange] = useState({
    date_from: new Date(new Date().getFullYear(), 0, 1).toISOString().split('T')[0], // Start of year
    date_to: new Date().toISOString().split('T')[0], // Today
  });

  // Fetch dashboard data
  const fetchDashboard = async () => {
    try {
      setLoading(true);
      setError(null);
      
      const data = await dashboardAPI.getSummary(dateRange);
      setSummary(data);
    } catch (err) {
      console.error("Error fetching dashboard:", err);
      setError(err.response?.data?.detail || "Failed to load dashboard");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchDashboard();
  }, [dateRange]);

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD',
      minimumFractionDigits: 0,
      maximumFractionDigits: 0,
    }).format(amount);
  };

  const formatNumber = (num) => {
    return new Intl.NumberFormat('en-US').format(num);
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold">CEO Dashboard</h1>
          <p className="text-muted-foreground mt-1">
            Overview of company payroll and workforce metrics
          </p>
        </div>
        <div className="flex gap-2">
          <Button variant="outline" onClick={fetchDashboard}>
            Refresh
          </Button>
        </div>
      </div>

      {error && (
        <div className="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded">
          {error}
        </div>
      )}

      {/* Key Metrics Cards */}
      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">
              Total Payroll YTD
            </CardTitle>
            <DollarSign className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {loading ? (
                <Loader2 className="animate-spin h-6 w-6" />
              ) : (
                formatCurrency(summary.totals.total_payroll_ytd)
              )}
            </div>
            <p className="text-xs text-muted-foreground mt-1">
              Year to date payroll expenses
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">
              Active Headcount
            </CardTitle>
            <Users className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {loading ? (
                <Loader2 className="animate-spin h-6 w-6" />
              ) : (
                formatNumber(summary.totals.active_headcount)
              )}
            </div>
            <p className="text-xs text-muted-foreground mt-1">
              Currently active employees
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">
              Avg Compensation
            </CardTitle>
            <TrendingUp className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {loading ? (
                <Loader2 className="animate-spin h-6 w-6" />
              ) : (
                formatCurrency(summary.totals.avg_compensation)
              )}
            </div>
            <p className="text-xs text-muted-foreground mt-1">
              Average monthly salary
            </p>
          </CardContent>
        </Card>

        <Card>
          <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
            <CardTitle className="text-sm font-medium">
              Benefits Cost YTD
            </CardTitle>
            <Gift className="h-4 w-4 text-muted-foreground" />
          </CardHeader>
          <CardContent>
            <div className="text-2xl font-bold">
              {loading ? (
                <Loader2 className="animate-spin h-6 w-6" />
              ) : (
                formatCurrency(summary.totals.benefits_cost_ytd)
              )}
            </div>
            <p className="text-xs text-muted-foreground mt-1">
              Total benefits expenses
            </p>
          </CardContent>
        </Card>
      </div>

      {/* Charts Section */}
      <div className="grid gap-4 md:grid-cols-2">
        {/* Earnings Over Time */}
        <Card className="col-span-2">
          <CardHeader>
            <CardTitle>Payroll Trends</CardTitle>
            <CardDescription>
              Monthly payroll expenses over time
            </CardDescription>
          </CardHeader>
          <CardContent>
            {loading ? (
              <div className="h-[300px] flex items-center justify-center">
                <Loader2 className="animate-spin h-8 w-8" />
              </div>
            ) : summary.timeseries && summary.timeseries.length > 0 ? (
              <ResponsiveContainer width="100%" height={300}>
                <LineChart data={summary.timeseries}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis 
                    dataKey="period_code" 
                    tick={{ fontSize: 12 }}
                  />
                  <YAxis 
                    tick={{ fontSize: 12 }}
                    tickFormatter={(value) => `$${(value / 1000).toFixed(0)}k`}
                  />
                  <Tooltip 
                    formatter={(value) => formatCurrency(value)}
                    labelStyle={{ color: '#000' }}
                  />
                  <Legend />
                  <Line 
                    type="monotone" 
                    dataKey="total_earnings" 
                    stroke="#8884d8" 
                    strokeWidth={2}
                    name="Total Earnings"
                  />
                </LineChart>
              </ResponsiveContainer>
            ) : (
              <div className="h-[300px] flex items-center justify-center text-muted-foreground">
                No payroll data available for selected period
              </div>
            )}
          </CardContent>
        </Card>

        {/* Employee Count by Period */}
        <Card>
          <CardHeader>
            <CardTitle>Headcount by Period</CardTitle>
            <CardDescription>
              Active employees per pay period
            </CardDescription>
          </CardHeader>
          <CardContent>
            {loading ? (
              <div className="h-[250px] flex items-center justify-center">
                <Loader2 className="animate-spin h-8 w-8" />
              </div>
            ) : summary.timeseries && summary.timeseries.length > 0 ? (
              <ResponsiveContainer width="100%" height={250}>
                <BarChart data={summary.timeseries}>
                  <CartesianGrid strokeDasharray="3 3" />
                  <XAxis dataKey="period_code" tick={{ fontSize: 10 }} />
                  <YAxis tick={{ fontSize: 12 }} />
                  <Tooltip />
                  <Bar dataKey="employee_count" fill="#82ca9d" name="Employees" />
                </BarChart>
              </ResponsiveContainer>
            ) : (
              <div className="h-[250px] flex items-center justify-center text-muted-foreground">
                No data available
              </div>
            )}
          </CardContent>
        </Card>

        {/* Quick Actions */}
        <Card>
          <CardHeader>
            <CardTitle>Quick Actions</CardTitle>
            <CardDescription>
              Common tasks and shortcuts
            </CardDescription>
          </CardHeader>
          <CardContent className="space-y-2">
            <Button variant="outline" className="w-full justify-start" asChild>
              <a href="/employees">
                <Users className="mr-2 h-4 w-4" />
                View All Employees
              </a>
            </Button>
            <Button variant="outline" className="w-full justify-start" asChild>
              <a href="/salaries">
                <DollarSign className="mr-2 h-4 w-4" />
                Salary Management
              </a>
            </Button>
            <Button variant="outline" className="w-full justify-start" asChild>
              <a href="/benefits">
                <Gift className="mr-2 h-4 w-4" />
                Benefits Overview
              </a>
            </Button>
            <Button variant="outline" className="w-full justify-start" asChild>
              <a href="/departments">
                <Calendar className="mr-2 h-4 w-4" />
                Department Reports
              </a>
            </Button>
          </CardContent>
        </Card>
      </div>

      {/* Date Range Selector */}
      <Card>
        <CardHeader>
          <CardTitle>Date Range</CardTitle>
          <CardDescription>
            Select date range for dashboard metrics
          </CardDescription>
        </CardHeader>
        <CardContent>
          <div className="flex gap-4 items-end">
            <div className="flex-1">
              <label className="text-sm font-medium">From</label>
              <input
                type="date"
                value={dateRange.date_from}
                onChange={(e) => setDateRange({ ...dateRange, date_from: e.target.value })}
                className="w-full px-3 py-2 border rounded-md mt-1"
              />
            </div>
            <div className="flex-1">
              <label className="text-sm font-medium">To</label>
              <input
                type="date"
                value={dateRange.date_to}
                onChange={(e) => setDateRange({ ...dateRange, date_to: e.target.value })}
                className="w-full px-3 py-2 border rounded-md mt-1"
              />
            </div>
            <Button onClick={fetchDashboard}>Apply</Button>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
