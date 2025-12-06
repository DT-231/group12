"use client";

import React from "react";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  ArrowUpDown,
  Edit,
  Trash2,
} from "lucide-react";

const benefitsData = [
  {
    benefit: "Advance payment and loan company",
    amount: "0",
  },
  {
    benefit: "Borrow the car company",
    amount: "$200",
  },
  {
    benefit: "Conveyance Allowance",
    amount: "$500",
  },
  {
    benefit: "House Rent Allowance",
    amount: "$150",
  },
  {
    benefit: "Health Insurance",
    amount: "$300",
  },
];

const employeeBenefitsData = [
    { id: 1, name: "Marvin McKinney", department: "Engineering", position: "Design director", totalBenefits: "$1,500", healthInsurance: "$400", housingAllowance: "0", transportAllowance: "$300" },
    { id: 5, name: "Ronald Richards", department: "IT", position: "Associate", totalBenefits: "$ 800", healthInsurance: "$300", housingAllowance: "$500", transportAllowance: "$200" },
    { id: 3, name: "Leslie Alexander", department: "HSEQ", position: "Senior Manager", totalBenefits: "$2,000", healthInsurance: "$500", housingAllowance: "$300", transportAllowance: "$200" },
    { id: 7, name: "Darlene Robertson", department: "Manning", position: "Middle L2", totalBenefits: "$1,000", healthInsurance: "$300", housingAllowance: "$600", transportAllowance: "$300" },
    { id: 2, name: "Brooklyn Simmons", department: "Operations", position: "Senior L3", totalBenefits: "$1,800", healthInsurance: "$500", housingAllowance: "$700", transportAllowance: "$400" },
    { id: 6, name: "Arlene McCoy", department: "Human Resources", position: "Team lead", totalBenefits: "$ 1,200", healthInsurance: "$300", housingAllowance: "$800", transportAllowance: "$500" },
    { id: 4, name: "Devon Lane", department: "IT", position: "Junor L1", totalBenefits: "$600", healthInsurance: "$300", housingAllowance: "$900", transportAllowance: "$600" },
    { id: 8, name: "Jerome Bell", department: "Maintenance", position: "Intern", totalBenefits: "$ 300", healthInsurance: "0", housingAllowance: "0", transportAllowance: "$300" },
];



export default function BenefitsPage() {
  return (
    <>
          <h1 className="text-3xl font-bold">Benefits</h1>
          <div className="border rounded-md bg-background">
            <Table>
              <TableHeader>
                <TableRow>
                  <TableHead className="w-[700px]">
                    <div className="flex items-center">
                      Benefit
                      <ArrowUpDown className="ml-2 h-4 w-4" />
                    </div>
                  </TableHead>
                  <TableHead className="text-center">Amount</TableHead>
                </TableRow>
              </TableHeader>
              <TableBody>
                {benefitsData.map((item, index) => (
                  <TableRow key={index}>
                    <TableCell>{item.benefit}</TableCell>
                    <TableCell className="text-center font-medium">{item.amount}</TableCell>
                  </TableRow>
                ))}
              </TableBody>
            </Table>
          </div>
          
          <div className="p-2.5 bg-background rounded-md space-y-2.5">
            <div className="p-2.5">
                 <Input
                    placeholder="Filter department name"
                    className="w-[384px] h-10"
                />
            </div>
            <div className="border rounded-md">
                 <Table>
                    <TableHeader>
                        <TableRow className="bg-muted hover:bg-muted">
                            <TableHead className="text-center">ID</TableHead>
                            <TableHead className="text-center">Name</TableHead>
                            <TableHead className="text-center">Department</TableHead>
                            <TableHead className="text-center">Position</TableHead>
                            <TableHead className="text-center">Total Benefits</TableHead>
                            <TableHead className="text-center">Health Insurance</TableHead>
                            <TableHead className="text-center">Housing Allowance</TableHead>
                            <TableHead className="text-center">Transport Allowance</TableHead>
                            <TableHead className="text-center">Action</TableHead>
                        </TableRow>
                    </TableHeader>
                    <TableBody>
                        {employeeBenefitsData.map((employee) => (
                            <TableRow key={employee.id}>
                                <TableCell className="text-center font-medium">{employee.id}</TableCell>
                                <TableCell className="text-center font-medium">{employee.name}</TableCell>
                                <TableCell className="text-center font-medium">{employee.department}</TableCell>
                                <TableCell className="text-center font-medium">{employee.position}</TableCell>
                                <TableCell className="text-center font-medium">{employee.totalBenefits}</TableCell>
                                <TableCell className="text-center font-medium">{employee.healthInsurance}</TableCell>
                                <TableCell className="text-center font-medium">{employee.housingAllowance}</TableCell>
                                <TableCell className="text-center font-medium">{employee.transportAllowance}</TableCell>
                                <TableCell>
                                    <div className="flex items-center justify-center gap-2.5">
                                        <Button variant="ghost" size="icon">
                                            <Edit className="h-5 w-5" />
                                        </Button>
                                        <Button variant="ghost" size="icon">
                                            <Trash2 className="h-5 w-5" />
                                        </Button>
                                    </div>
                                </TableCell>
                            </TableRow>
                        ))}
                    </TableBody>
                 </Table>
            </div>
            <div className="flex items-center justify-between p-2.5">
                <p className="text-sm text-muted-foreground">0 of 8 row(s) selected.</p>
                <div className="flex items-center gap-2">
                    <Button variant="outline" size="sm" disabled>Previous</Button>
                    <Button variant="outline" size="sm" disabled>Next</Button>
                </div>
            </div>
          </div>
    </>
  );
}
