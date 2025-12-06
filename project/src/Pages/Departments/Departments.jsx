
import * as React from "react";
import {
  Building2,
  Briefcase,
  Edit,
  Trash,
  Users,
} from "lucide-react";
import { Line, LineChart, CartesianGrid, XAxis, YAxis } from "recharts";
import {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
} from "@/components/ui/chart";
import { Button } from "@/components/ui/button";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";

const departmentsData = [
  {
    id: "1",
    departmentName: "Technology",
    employeeCount: "185",
    address: "Room 4rd, 2th Floor,3890 Poplar Dr.",
    email: "binhan628@gmail.com",
    phoneNumber: "090 888 8888",
    notes: "Battery life meter seems to be off by ~10%...",
  },
  {
    id: "5",
    departmentName: "Unassigned",
    employeeCount: "740",
    address: "Room 4rd, 6th Floor,3890 Poplar Dr.",
    email: "Buford40@hotmail.com",
    phoneNumber: "034 567 8910",
    notes: "User is having issues pairing his iPhone...",
  },
  {
    id: "3",
    departmentName: "Interns",
    employeeCount: "423",
    address: "Room 3rd, 2th Floor,3890 Poplar Dr.",
    email: "Cynthia99@gmail.com",
    phoneNumber: "090 888 8888",
    notes: "User is receiving duplicates for each alert...",
  },
  {
    id: "7",
    departmentName: "Finance",
    employeeCount: "877",
    address: "Room 4rd, 5th Floor,3890 Poplar Dr.",
    email: "Coleman45@gmail.com",
    phoneNumber: "034 567 8910",
    notes: "PorchCam camera does not seem to be responding...",
  },
  {
    id: "2",
    departmentName: "R&D",
    employeeCount: "357",
    address: "Room 2st, 6th Floor,7529 E. Pecan St.",
    email: "Orie_Fay@hotmail.com",
    phoneNumber: "091 345 6789",
    notes: "Complaint that PorchCam can't pick up voices...",
  },
  {
    id: "6",
    departmentName: "Brand",
    employeeCount: "922",
    address: "Room 1st, 6th Floor,7529 E. Pecan St.",
    email: "ckctm12@gmail.com",
    phoneNumber: "099 123 4567",
    notes: "The PorchCam siren will sometimes go off...",
  },
  {
    id: "4",
    departmentName: "Account Management",
    employeeCount: "426",
    address: "Room 3st, 6th Floor,7529 E. Pecan St.",
    email: "ckctm12@gmail.com",
    phoneNumber: "090 888 8888",
    notes: "User reports that the images sometimes 'fuzz out'...",
  },
  {
    id: "8",
    departmentName: "Sales Department",
    employeeCount: "583",
    address: "Room 3rd, 5th Floor,3890 Poplar Dr.",
    email: "Dock48@yahoo.com",
    phoneNumber: "090 123 4567",
    notes: "Reports that the alarm siren will make a short sound...",
  },
];

const chartData = [
    { quarter: "Q1 2024", Technology: 185, Finance: 877, Sales: 583, Brand: 922, Interns: 423, RD: 357 },
    { quarter: "Q2 2024", Technology: 250, Finance: 800, Sales: 620, Brand: 850, Interns: 450, RD: 380 },
    { quarter: "Q3 2024", Technology: 300, Finance: 750, Sales: 700, Brand: 800, Interns: 500, RD: 400 },
    { quarter: "Q4 2024", Technology: 450, Finance: 700, Sales: 750, Brand: 750, Interns: 550, RD: 420 },
  ];
  
  const chartConfig = {
    Technology: { label: "Technology", color: "#2563eb" },
    Finance: { label: "Finance", color: "#60a5fa" },
    Sales: { label: "Sales", color: "#16a34a" },
    Brand: { label: "Brand", color: "#4ade80" },
    Interns: { label: "Interns", color: "#f97316" },
    RD: { label: "R&D", color: "#fb923c" },
  };

export default function DepartmentDashboard() {
  return (
    <>
      <StatsCards />
      <DepartmentTable />
      <EmployeeGrowthChart />
    </>
  );
}



const StatsCards = () => (
    <div>
        <h1 className="text-2xl font-bold mb-4">Department Overview</h1>
        <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
            <Card>
                <CardContent className="flex items-center gap-8 p-6">
                <Building2 className="w-12 h-12 text-muted-foreground" />
                <div>
                    <p className="text-2xl font-semibold text-card-foreground">5</p>
                    <p className="text-xs text-muted-foreground">Total Department</p>
                </div>
                </CardContent>
            </Card>
            <Card>
                <CardContent className="flex items-center gap-8 p-6">
                <Users className="w-12 h-12 text-muted-foreground" />
                <div>
                    <p className="text-2xl font-semibold">4498</p>
                    <p className="text-xs text-muted-foreground">Working Employees</p>
                </div>
                </CardContent>
            </Card>
            <Card>
                <CardContent className="flex items-center gap-8 p-6">
                <Briefcase className="w-12 h-12 text-muted-foreground" />
                <div>
                    <p className="text-2xl font-semibold text-card-foreground">37</p>
                    <p className="text-xs text-muted-foreground">Senior Employees</p>
                </div>
                </CardContent>
            </Card>
            <Card>
                <CardContent className="flex items-center gap-8 p-6">
                <Users className="w-12 h-12 text-muted-foreground" />
                <div>
                    <p className="text-2xl font-semibold text-card-foreground">4513</p>
                    <p className="text-xs text-muted-foreground">Total Employees</p>
                </div>
                </CardContent>
            </Card>
        </div>
    </div>
);

const DepartmentTable = () => (
  <Card>
    <div className="py-4 px-6 flex items-center justify-between">
      <Input
        placeholder="Filter department name..."
        className="max-w-sm h-10"
      />
      <Button>Create</Button>
    </div>
    <div className="overflow-x-auto">
        <Table>
            <TableHeader>
                <TableRow>
                <TableHead className="w-[50px] text-center">ID</TableHead>
                <TableHead className="w-[200px] text-center">Department Name</TableHead>
                <TableHead className="w-[110px] text-center">Employee Count</TableHead>
                <TableHead className="w-[200px] text-center">Address</TableHead>
                <TableHead className="w-[170px] text-center">Email</TableHead>
                <TableHead className="w-[120px] text-center">Phone Number</TableHead>
                <TableHead className="w-[200px] text-center">Notes</TableHead>
                <TableHead className="w-[80px] text-center">Action</TableHead>
                </TableRow>
            </TableHeader>
            <TableBody>
                {departmentsData.map((dept) => (
                <TableRow key={dept.id}>
                    <TableCell className="text-center font-medium">{dept.id}</TableCell>
                    <TableCell className="text-center font-medium">{dept.departmentName}</TableCell>
                    <TableCell className="text-center font-medium">{dept.employeeCount}</TableCell>
                    <TableCell className="text-center font-medium text-xs">{dept.address}</TableCell>
                    <TableCell className="text-center font-medium text-xs">{dept.email}</TableCell>
                    <TableCell className="text-center font-medium">{dept.phoneNumber}</TableCell>
                    <TableCell className="text-center font-medium text-xs truncate max-w-[200px]">{dept.notes}</TableCell>
                    <TableCell className="text-center">
                    <div className="flex items-center justify-center gap-2">
                        <Button variant="ghost" size="icon" className="h-8 w-8">
                        <Edit className="h-4 w-4" />
                        </Button>
                        <Button variant="ghost" size="icon" className="h-8 w-8">
                        <Trash className="h-4 w-4" />
                        </Button>
                    </div>
                    </TableCell>
                </TableRow>
                ))}
            </TableBody>
        </Table>
    </div>
    <div className="flex items-center justify-between p-4 border-t">
      <div className="text-sm text-muted-foreground">
        0 of 8 row(s) selected.
      </div>
      <div className="flex items-center gap-2">
        <Button variant="outline" size="sm" disabled>
          Previous
        </Button>
        <Button variant="outline" size="sm" disabled>
          Next
        </Button>
      </div>
    </div>
  </Card>
);

const EmployeeGrowthChart = () => (
    <Card>
      <CardHeader>
        <CardTitle>Employee Growth by Department</CardTitle>
        <CardDescription>Quarterly employee growth across different departments in 2024</CardDescription>
      </CardHeader>
      <CardContent>
        <ChartContainer config={chartConfig} className="min-h-[300px] w-full">
          <LineChart accessibilityLayer data={chartData}>
            <CartesianGrid strokeDasharray="3 3" />
            <XAxis
              dataKey="quarter"
              tickLine={false}
              tickMargin={10}
              axisLine={false}
            />
            <YAxis />
            <ChartTooltip content={<ChartTooltipContent />} />
            {Object.keys(chartConfig).map((key) => (
              <Line 
                key={key} 
                type="monotone"
                dataKey={key} 
                stroke={chartConfig[key].color}
                strokeWidth={2}
                dot={{ fill: chartConfig[key].color, strokeWidth: 2, r: 4 }}
                activeDot={{ r: 6, stroke: chartConfig[key].color, strokeWidth: 2 }}
              />
            ))}
          </LineChart>
        </ChartContainer>
      </CardContent>
    </Card>
);
