"use client";

import * as React from "react";
import {
  AlertTriangle,
  Building,
  CalendarOff,
  ChevronsUpDown,
  DollarSign,
  Edit,
  Gift,
  PartyPopper,
  Trash,
  User,
} from "lucide-react";

import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Input } from "@/components/ui/input";

const annualLeaveData = [
    { type: 'Vacation Day', jan: 0, feb: 0, mar: 0, apr: 0, may: 0, jun: 0, jul: 2, aug: 0, sep: 0, oct: 0, nov: 0, dec: 0 },
    { type: 'No Reason', jan: 0, feb: 0, mar: 0, apr: 1, may: 0, jun: 0, jul: 0, aug: 0, sep: 0, oct: 0, nov: 0, dec: 0 },
    { type: 'Reason', jan: 0, feb: 0, mar: 0, apr: 0, may: 0, jun: 0, jul: 0, aug: 5, sep: 0, oct: 0, nov: 0, dec: 0 },
    { type: 'Sick / Maternity / Burn Month', jan: 0, feb: 0, mar: 0, apr: 0, may: 0, jun: 0, jul: 0, aug: 0, sep: 0, oct: 0, nov: 0, dec: 0 },
];

const employeeLeaveRecords = [
    { id: 1, name: 'Marvin McKinney', department: 'Engineering', position: 'Design director', totalLeave: 18, leaveUsed: 7, lastLeaveType: 'Vacation', exceeding: 0 },
    { id: 5, name: 'Ronald Richards', department: 'IT', position: 'Associate', totalLeave: 15, leaveUsed: 3, lastLeaveType: 'Sick', exceeding: 0 },
    { id: 3, name: 'Leslie Alexander', department: 'HSEQ', position: 'Senior Manager', totalLeave: 17, leaveUsed: 10, lastLeaveType: 'Vacation', exceeding: 0 },
    { id: 7, name: 'Darlene Robertson', department: 'Manning', position: 'Middle L2', totalLeave: 12, leaveUsed: 5, lastLeaveType: 'Sick', exceeding: 0 },
    { id: 2, name: 'Brooklyn Simmons', department: 'Operations', position: 'Senior L3', totalLeave: 17, leaveUsed: 8, lastLeaveType: 'Maternity', exceeding: 0 },
    { id: 6, name: 'Arlene McCoy', department: 'Human Resources', position: 'Team lead', totalLeave: 20, leaveUsed: 10, lastLeaveType: 'Sick', exceeding: 0 },
    { id: 4, name: 'Devon Lane', department: 'IT', position: 'Junor L1', totalLeave: 17, leaveUsed: 1, lastLeaveType: 'Maternity', exceeding: 0 },
    { id: 8, name: 'Jerome Bell', department: 'Maintenance', position: 'Intern', totalLeave: 12, leaveUsed: 3, lastLeaveType: 'Vacation', exceeding: 0 },
];



export default function VacationDaysPage() {
    const summaryCards = [
        { title: "Employees", icon: User },
        { title: "Departments", icon: Building },
        { title: "Benefits", icon: Gift },
        { title: "Earnings", icon: DollarSign },
        { title: "Day Off", icon: CalendarOff },
        { title: "Hiring Anniversary", icon: PartyPopper },
        { title: "Exceeding Day Off", icon: AlertTriangle },
    ];
    
    return (
        <>
                    <h1 className="text-2xl font-bold">Summary</h1>
                    <div className="grid gap-5 grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 xl:grid-cols-7">
                        {summaryCards.map((card, index) => (
                            <Card key={index} className="shadow-sm">
                                <CardContent className="flex items-center justify-center gap-5 p-4 h-20">
                                    <card.icon className="h-12 w-12 text-muted-foreground" />
                                    <p className="text-base font-medium">{card.title}</p>
                                </CardContent>
                            </Card>
                        ))}
                    </div>

                    <Card className="shadow-sm">
                        <CardHeader>
                            <CardTitle className="text-2xl font-bold">Annual Leave Statistics</CardTitle>
                        </CardHeader>
                        <CardContent className="p-5 space-y-2">
                             <div className="flex justify-end">
                                <Select>
                                    <SelectTrigger className="w-[87px]">
                                        <SelectValue placeholder="Year" />
                                    </SelectTrigger>
                                    <SelectContent>
                                        <SelectItem value="2024">2024</SelectItem>
                                        <SelectItem value="2023">2023</SelectItem>
                                        <SelectItem value="2022">2022</SelectItem>
                                    </SelectContent>
                                </Select>
                            </div>
                            <div className="rounded-md border overflow-x-auto">
                                <Table>
                                    <TableHeader>
                                        <TableRow>
                                            <TableHead className="w-[200px]">Day off</TableHead>
                                            {['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'].map(month => (
                                                <TableHead key={month} className="text-center">{month}</TableHead>
                                            ))}
                                        </TableRow>
                                    </TableHeader>
                                    <TableBody>
                                        {annualLeaveData.map((row) => (
                                            <TableRow key={row.type}>
                                                <TableCell className="font-medium">{row.type}</TableCell>
                                                <TableCell className="text-center">{row.jan}</TableCell>
                                                <TableCell className="text-center">{row.feb}</TableCell>
                                                <TableCell className="text-center">{row.mar}</TableCell>
                                                <TableCell className="text-center">{row.apr}</TableCell>
                                                <TableCell className="text-center">{row.may}</TableCell>
                                                <TableCell className="text-center">{row.jun}</TableCell>
                                                <TableCell className="text-center">{row.jul}</TableCell>
                                                <TableCell className="text-center">{row.aug}</TableCell>
                                                <TableCell className="text-center">{row.sep}</TableCell>
                                                <TableCell className="text-center">{row.oct}</TableCell>
                                                <TableCell className="text-center">{row.nov}</TableCell>
                                                <TableCell className="text-center">{row.dec}</TableCell>
                                            </TableRow>
                                        ))}
                                    </TableBody>
                                </Table>
                            </div>
                            <div className="text-center pt-2 text-base font-medium">Total DayOff in Year : 8</div>
                        </CardContent>
                    </Card>

                    <Card className="shadow-sm">
                        <CardHeader>
                            <CardTitle className="text-2xl font-bold">Employee Leave Records</CardTitle>
                        </CardHeader>
                        <CardContent className="p-5 space-y-4">
                            <Input placeholder="Filter department name" className="max-w-sm"/>
                            <div className="rounded-md border">
                                <Table>
                                    <TableHeader>
                                        <TableRow>
                                            <TableHead className="text-center">ID</TableHead>
                                            <TableHead>Name</TableHead>
                                            <TableHead>Department</TableHead>
                                            <TableHead>Position</TableHead>
                                            <TableHead className="text-center">Total Leave Allowed</TableHead>
                                            <TableHead className="text-center">Leave Used</TableHead>
                                            <TableHead>Last Leave Type</TableHead>
                                            <TableHead className="text-center">Exceeding</TableHead>
                                            <TableHead className="text-center">Action</TableHead>
                                        </TableRow>
                                    </TableHeader>
                                    <TableBody>
                                        {employeeLeaveRecords.map((record) => (
                                            <TableRow key={record.id}>
                                                <TableCell className="text-center">{record.id}</TableCell>
                                                <TableCell className="font-medium">{record.name}</TableCell>
                                                <TableCell>{record.department}</TableCell>
                                                <TableCell>{record.position}</TableCell>
                                                <TableCell className="text-center">{record.totalLeave}</TableCell>
                                                <TableCell className="text-center">{record.leaveUsed}</TableCell>
                                                <TableCell>{record.lastLeaveType}</TableCell>
                                                <TableCell className="text-center">{record.exceeding}</TableCell>
                                                <TableCell>
                                                    <div className="flex justify-center items-center gap-2.5">
                                                        <Button variant="ghost" size="icon" className="h-8 w-8">
                                                            <Edit className="h-4 w-4"/>
                                                        </Button>
                                                        <Button variant="ghost" size="icon" className="h-8 w-8">
                                                            <Trash className="h-4 w-4"/>
                                                        </Button>
                                                    </div>
                                                </TableCell>
                                            </TableRow>
                                        ))}
                                    </TableBody>
                                </Table>
                            </div>
                             <div className="flex items-center justify-between pt-2">
                                <div className="text-sm text-muted-foreground">
                                    0 of 8 row(s) selected.
                                </div>
                                <div className="flex items-center gap-2">
                                    <Button variant="outline" size="sm" disabled>Previous</Button>
                                    <Button variant="outline" size="sm" disabled>Next</Button>
                                </div>
                            </div>
                        </CardContent>
                    </Card>
        </>
    );
}
