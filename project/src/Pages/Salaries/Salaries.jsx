"use client"

import * as React from "react"
import {
  Edit,
  Trash,
} from "lucide-react"

import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table"
import { Badge } from "@/components/ui/badge"

const salariesData = [
  { id: 1, name: "Marvin McKinney", department: "Engineering", position: "Design director", type: "intern", basicPay: "15,000 $", totalEarnings: "17,500 $", totalBenefits: "0 $", netPay: "3,200 $" },
  { id: 5, name: "Ronald Richards", department: "IT", position: "Associate", type: "fulltime", basicPay: "16,000 $", totalEarnings: "17,800 $", totalBenefits: "1,000 $", netPay: "28,000 $" },
  { id: 3, name: "Leslie Alexander", department: "HSEQ", position: "Senior Manager", type: "fulltime", basicPay: "50,000 $", totalEarnings: "55,000 $", totalBenefits: "400 $", netPay: "18,000 $" },
  { id: 7, name: "Darlene Robertson", department: "Manning", position: "Middle L2", type: "fulltime", basicPay: "25,000 $", totalEarnings: "27,000 $", totalBenefits: "1,000 $", netPay: "24,000 $" },
  { id: 2, name: "Brooklyn Simmons", department: "Operations", position: "Senior L3", type: "fulltime", basicPay: "30,000 $", totalEarnings: "34,000 $", totalBenefits: "700 $", netPay: "18,000 $" },
  { id: 6, name: "Arlene McCoy", department: "Human Resources", position: "Team lead", type: "fulltime", basicPay: "20,000 $", totalEarnings: "23,000 $", totalBenefits: "1,500 $ ", netPay: "35,500 $" },
  { id: 4, name: "Devon Lane", department: "IT", position: "Junor L1", type: "fulltime", basicPay: "10,000 $", totalEarnings: "11,000 $", totalBenefits: "2,000 $", netPay: "57,000 $" },
  { id: 8, name: "Jerome Bell", department: "Maintenance", position: "Intern", type: "fulltime", basicPay: "3,000 $", totalEarnings: "3,200 $", totalBenefits: "500 $", netPay: "11,500 $" },
];

const SalariesTable = () => (
  <div className="bg-background rounded-lg p-2.5 space-y-2.5">
    <div className="py-2.5">
      <Input placeholder="Filter department name" className="max-w-sm h-10" />
    </div>
    <div className="border rounded-lg">
      <Table>
        <TableHeader className="bg-muted">
          <TableRow>
            <TableHead className="w-[50px] text-center">ID</TableHead>
            <TableHead className="w-[200px] text-center">Name</TableHead>
            <TableHead className="w-[150px] text-center">Department</TableHead>
            <TableHead className="w-[150px] text-center">Position</TableHead>
            <TableHead className="w-[70px] text-center">Type</TableHead>
            <TableHead className="w-[120px] text-center">Basic Pay</TableHead>
            <TableHead className="w-[120px] text-center">Total Earnings</TableHead>
            <TableHead className="w-[120px] text-center">Total Benefits</TableHead>
            <TableHead className="w-[90px] text-center">Net Pay</TableHead>
            <TableHead className="w-[80px] text-center">Action</TableHead>
          </TableRow>
        </TableHeader>
        <TableBody>
          {salariesData.map((row) => (
            <TableRow key={row.id}>
              <TableCell className="text-center font-medium">{row.id}</TableCell>
              <TableCell className="text-center font-medium">{row.name}</TableCell>
              <TableCell className="text-center font-medium">{row.department}</TableCell>
              <TableCell className="text-center font-medium">{row.position}</TableCell>
              <TableCell className="text-center font-medium">{row.type}</TableCell>
              <TableCell className="text-center font-medium">{row.basicPay}</TableCell>
              <TableCell className="text-center font-medium">{row.totalEarnings}</TableCell>
              <TableCell className="text-center font-medium">{row.totalBenefits}</TableCell>
              <TableCell className="text-center font-medium">{row.netPay}</TableCell>
              <TableCell>
                <div className="flex items-center justify-center gap-2.5">
                  <Button variant="ghost" size="icon" onClick={() => console.log('Edit', row.id)}>
                    <Edit className="h-5 w-5" />
                  </Button>
                  <Button variant="ghost" size="icon" onClick={() => console.log('Delete', row.id)}>
                    <Trash className="h-5 w-5" />
                  </Button>
                </div>
              </TableCell>
            </TableRow>
          ))}
        </TableBody>
      </Table>
    </div>
    <div className="flex items-center justify-between p-2.5">
      <p className="text-sm text-muted-foreground">0 of 4 row(s) selected.</p>
      <div className="flex items-center gap-2">
        <Button variant="outline" size="sm" disabled>Previous</Button>
        <Button variant="outline" size="sm" disabled>Next</Button>
      </div>
    </div>
  </div>
);

const calculationData = [
    { type: "Basic Pay", formula: "Basic × 100%", calculation: "20,000 × 100%", amount: "$20,000", notes: "Monthly base salary" },
    { type: "Overtime", formula: "(Basic/160) × 1.5 × 12h", calculation: "125 × 1.5 × 12", amount: "$2,250", notes: "12 hours of overtime (1.5× hourly rate)" },
    { type: "Holiday Pay", formula: "Basic × 5%", calculation: "20,000 × 5%", amount: "$1,000", notes: "Fixed holiday and allowance payment" },
    { type: "Performance Bonus", formula: "Basic × 15% × 10%", calculation: "20,000 × 15% × 0.10", amount: "$300", notes: "KPI achieved: 110% ✓" },
    { type: "Insurance & Tax Deduction", formula: "Basic × (-10%)", calculation: "20,000 × (-10%)", amount: "–$2,000", notes: "Deductions for social, health, and income tax" },
];

const SalaryDetails = () => (
    <div className="bg-background rounded-md p-2.5 space-y-5">
        <div className="flex justify-between items-start bg-muted p-2.5 rounded-md">
            <div className="space-y-1">
                <h2 className="text-xl font-medium">Arlene McCoy</h2>
                <p className="text-sm text-muted-foreground">Team lead - Human Resources</p>
            </div>
            <div className="flex items-center gap-2.5">
                <Badge className="border border-foreground bg-muted text-foreground hover:bg-muted text-base font-medium py-1 px-2.5">Basic pay : 20,000$</Badge>
                <Badge className="border-[#17803D] bg-[#B1EDC7] text-[#17803D] hover:bg-[#B1EDC7] text-base font-medium py-1 px-2.5">KPI : 110%</Badge>
                <Badge className="border-[#1E4ED8] bg-[#C4CEEA] text-[#1E4ED8] hover:bg-[#C4CEEA] text-base font-medium py-1 px-2.5">OT : 12h</Badge>
            </div>
        </div>

        <div className="px-2.5">
             <h3 className="text-2xl font-bold">Detailed Salary Calculation</h3>
        </div>

        <div className="flex rounded-md border">
            <div className="flex flex-col flex-1">
                <div className="h-12 flex items-center px-4 bg-muted font-normal text-muted-foreground text-sm rounded-tl-md">Earning Type</div>
                {calculationData.map((item, index) => <div key={index} className="h-[52px] flex items-center px-4 border-t text-sm font-medium">{item.type}</div>)}
                <div className="h-[52px] flex items-center p-4 border-t bg-muted rounded-bl-md font-medium text-sm">Total Earnings</div>
            </div>
            <div className="flex flex-col flex-1 border-l">
                 <div className="h-12 flex items-center px-4 bg-muted font-normal text-muted-foreground text-sm">Formula</div>
                {calculationData.map((item, index) => <div key={index} className="h-[52px] flex items-center px-4 border-t text-sm font-medium">{item.formula}</div>)}
                <div className="h-[52px] flex items-center px-4 border-t bg-muted"></div>
            </div>
            <div className="flex flex-col flex-1 border-l">
                 <div className="h-12 flex items-center px-4 bg-muted font-normal text-muted-foreground text-sm">Calculation</div>
                {calculationData.map((item, index) => <div key={index} className="h-[52px] flex items-center px-4 border-t text-sm font-medium">{item.calculation}</div>)}
                <div className="h-[52px] flex items-center px-4 border-t bg-muted"></div>
            </div>
             <div className="flex flex-col w-[150px] border-l">
                 <div className="h-12 flex items-center px-4 bg-muted font-normal text-muted-foreground text-sm">Amount</div>
                {calculationData.map((item, index) => <div key={index} className="h-[52px] flex items-center justify-end px-4 border-t text-sm font-normal">{item.amount}</div>)}
                <div className="h-[52px] flex items-center justify-end px-4 border-t bg-muted font-normal text-sm">$21,550</div>
            </div>
             <div className="flex flex-col w-[298px] border-l">
                 <div className="h-12 flex items-center px-4 bg-muted font-normal text-muted-foreground text-sm rounded-tr-md">Notes</div>
                {calculationData.map((item, index) => <div key={index} className="h-[52px] flex items-center px-4 border-t text-sm font-normal">{item.notes}</div>)}
                <div className="h-[52px] flex items-center px-4 border-t bg-muted rounded-br-md"></div>
            </div>
        </div>
    </div>
);


export default function SalariesDashboard() {
  return (
    <div className="space-y-4">
      <h1 className="text-2xl font-bold text-center">Employee Salary Overview</h1>
      <SalariesTable />
      <SalaryDetails />
    </div>
  )
}
