"use client"

import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Avatar, AvatarImage } from "@/components/ui/avatar"
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion"
import { Badge } from "@/components/ui/badge"
import {
  GalleryVerticalEnd,
  LayoutDashboard,
  Users,
  Building,
  Receipt,
  CalendarOff,
  Gift,
  BellRing,
  Cake,
  Trophy,
  AlertTriangle,
  Edit,
  Trash,
  Menu,
} from "lucide-react"
import { Sheet, SheetContent, SheetTrigger } from "@/components/ui/sheet"

const employeeData = [
  {
    id: "1",
    name: "Marvin McKinney",
    department: "Engineering",
    position: "Design director",
    type: "intern",
    basicPay: "15,000 $",
    totalEarnings: "17,500 $",
    totalBenefits: "0 $",
    netPay: "3,200 $",
  },
  {
    id: "5",
    name: "Ronald Richards",
    department: "IT",
    position: "Associate",
    type: "fulltime",
    basicPay: "16,000 $",
    totalEarnings: "17,800 $",
    totalBenefits: "1,000 $",
    netPay: "28,000 $",
  },
  {
    id: "3",
    name: "Leslie Alexander",
    department: "HSEQ",
    position: "Senior Manager",
    type: "fulltime",
    basicPay: "50,000 $",
    totalEarnings: "55,000 $",
    totalBenefits: "400 $",
    netPay: "18,000 $",
  },
  {
    id: "7",
    name: "Darlene Robertson",
    department: "Manning",
    position: "Middle L2",
    type: "fulltime",
    basicPay: "25,000 $",
    totalEarnings: "27,000 $",
    totalBenefits: "1,000 $",
    netPay: "24,000 $",
  },
  {
    id: "2",
    name: "Brooklyn Simmons",
    department: "Operations",
    position: "Senior L3",
    type: "fulltime",
    basicPay: "30,000 $",
    totalEarnings: "34,000 $",
    totalBenefits: "700 $",
    netPay: "18,000 $",
  },
  {
    id: "6",
    name: "Arlene McCoy",
    department: "Human Resources",
    position: "Team lead",
    type: "fulltime",
    basicPay: "20,000 $",
    totalEarnings: "23,000 $",
    totalBenefits: "1,500 $ ",
    netPay: "35,500 $",
  },
  {
    id: "4",
    name: "Devon Lane",
    department: "IT",
    position: "Junor L1",
    type: "fulltime",
    basicPay: "10,000 $",
    totalEarnings: "11,000 $",
    totalBenefits: "2,000 $",
    netPay: "57,000 $",
  },
  {
    id: "8",
    name: "Jerome Bell",
    department: "Maintenance",
    position: "Intern",
    type: "fulltime",
    basicPay: "3,000 $",
    totalEarnings: "3,200 $",
    totalBenefits: "500 $",
    netPay: "11,500 $",
  },
]

const salaryDetailsData = [
    {
        type: "Basic Pay",
        formula: "Basic × 100%",
        calculation: "20,000 × 100%",
        amount: "$20,000",
        notes: "Monthly base salary"
    },
    {
        type: "Overtime",
        formula: "(Basic/160) × 1.5 × 12h",
        calculation: "125 × 1.5 × 12",
        amount: "$2,250",
        notes: "12 hours of overtime (1.5× hourly rate)"
    },
    {
        type: "Holiday Pay",
        formula: "Basic × 5%",
        calculation: "20,000 × 5%",
        amount: "$1,000",
        notes: "Fixed holiday and allowance payment"
    },
    {
        type: "Performance Bonus",
        formula: "Basic × 15% × 10%",
        calculation: "20,000 × 15% × 0.10",
        amount: "$300",
        notes: "KPI achieved: 110% ✓"
    },
    {
        type: "Insurance & Tax Deduction",
        formula: "Basic × (-10%)",
        calculation: "20,000 × (-10%)",
        amount: "–$2,000",
        notes: "Deductions for social, health, and income tax"
    }
]


const SidebarContent = () => (
    <div className="flex flex-col h-full">
      <div className="p-2">
        <div className="p-2 flex items-center gap-2 h-12 rounded-md">
          <div className="bg-sidebar-primary text-sidebar-primary-foreground h-8 w-8 rounded-lg flex items-center justify-center">
            <GalleryVerticalEnd className="h-4 w-4" />
          </div>
          <div className="flex flex-col">
            <p className="text-sm font-semibold text-sidebar-foreground">Hr and Pr</p>
            <p className="text-xs text-sidebar-foreground">System</p>
          </div>
        </div>
      </div>
      <nav className="flex flex-col gap-1 py-2 px-2">
        <Button variant="ghost" className="justify-start">
          <LayoutDashboard className="mr-2 h-4 w-4" />
          Dashboard
        </Button>
        <Button variant="ghost" className="justify-start">
          <Users className="mr-2 h-4 w-4" />
          Employees
        </Button>
        <Button variant="secondary" className="justify-start">
          <Building className="mr-2 h-4 w-4" />
          Departments
        </Button>
        <Button variant="default" className="justify-start">
          <Receipt className="mr-2 h-4 w-4" />
          Salaries
        </Button>
        <Button variant="ghost" className="justify-start">
          <CalendarOff className="mr-2 h-4 w-4" />
          Vacation Days
        </Button>
        <Button variant="ghost" className="justify-start">
          <Gift className="mr-2 h-4 w-4" />
          Benefits
        </Button>
      </nav>
      <div className="px-2">
      <Accordion type="single" collapsible defaultValue="item-1">
        <AccordionItem value="item-1" className="border-none">
          <AccordionTrigger className="text-sm font-medium hover:no-underline p-2 rounded-md text-sidebar-foreground">
            <div className="flex items-center gap-2">
              <BellRing className="h-4 w-4" />
              Notifications
            </div>
          </AccordionTrigger>
          <AccordionContent className="pl-5 pr-3.5 py-0.5 ml-3.5 border-l border-sidebar-border">
            <div className="flex flex-col gap-1 mt-1">
                <Button variant="ghost" size="sm" className="justify-start gap-2 h-8">
                    <Cake className="h-4 w-4"/>
                    Birthdays
                </Button>
                <Button variant="ghost" size="sm" className="justify-start gap-2 h-8">
                    <Trophy className="h-4 w-4"/>
                    Work Anniversaries
                </Button>
                <Button variant="ghost" size="sm" className="justify-start gap-2 h-8">
                    <AlertTriangle className="h-4 w-4"/>
                    Leave Day Exceeded
                </Button>
            </div>
          </AccordionContent>
        </AccordionItem>
      </Accordion>
      </div>
    </div>
  );
  

export default function EarningsPage() {
  return (
    <div className="flex min-h-screen bg-muted/40">
      <aside className="hidden lg:flex flex-col w-[230px] border-r bg-background">
        <SidebarContent />
      </aside>
      <div className="flex-1 flex flex-col">
        <header className="flex h-16 items-center justify-between lg:justify-end px-4 border-b bg-background">
          <div className="lg:hidden">
            <Sheet>
                <SheetTrigger asChild>
                    <Button variant="outline" size="icon">
                        <Menu className="h-6 w-6" />
                    </Button>
                </SheetTrigger>
                <SheetContent side="left" className="p-0 w-[230px]">
                    <SidebarContent />
                </SheetContent>
            </Sheet>
          </div>
          <div className="flex items-center gap-5">
            <Input
              type="search"
              placeholder="Search..."
              className="w-full md:w-[280px]"
            />
            <Avatar className="h-8 w-8">
              <AvatarImage src="https://github.com/shadcn.png" alt="@shadcn" />
            </Avatar>
          </div>
        </header>
        <main className="flex-1 p-4 md:p-6 lg:p-10 space-y-5">
          <h1 className="text-2xl font-bold text-center">Employee Salary Overview</h1>
          <div className="bg-background rounded-lg p-2.5">
            <div className="py-2.5">
              <Input
                placeholder="Filter department name"
                className="max-w-sm"
              />
            </div>
            <div className="rounded-md border">
              <Table>
                <TableHeader>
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
                  {employeeData.map((employee) => (
                    <TableRow key={employee.id}>
                      <TableCell className="font-medium text-center">{employee.id}</TableCell>
                      <TableCell className="font-medium text-center">{employee.name}</TableCell>
                      <TableCell className="font-medium text-center">{employee.department}</TableCell>
                      <TableCell className="font-medium text-center">{employee.position}</TableCell>
                      <TableCell className="font-medium text-center">{employee.type}</TableCell>
                      <TableCell className="font-medium text-center">{employee.basicPay}</TableCell>
                      <TableCell className="font-medium text-center">{employee.totalEarnings}</TableCell>
                      <TableCell className="font-medium text-center text-xs">{employee.totalBenefits}</TableCell>
                      <TableCell className="font-medium text-center text-xs">{employee.netPay}</TableCell>
                      <TableCell>
                        <div className="flex items-center justify-center gap-2.5">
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
            <div className="flex items-center justify-between p-2.5">
              <div className="text-sm text-muted-foreground">
                0 of 4 row(s) selected.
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
          </div>

          <div className="bg-background rounded-md p-2.5 space-y-5">
            <div className="bg-muted p-2.5 rounded-md flex flex-col md:flex-row justify-between items-start md:items-center gap-y-2.5">
                <div>
                    <h2 className="text-xl font-medium">Arlene McCoy</h2>
                    <p className="text-sm text-zinc-500">Team lead - Human Resources</p>
                </div>
                <div className="flex flex-wrap gap-2.5">
                    <Badge variant="secondary" className="border border-foreground text-base font-medium">Basic pay : 20,000$</Badge>
                    <Badge className="bg-green-200 text-green-800 border-green-800 text-base font-medium">KPI : 110%</Badge>
                    <Badge className="bg-blue-200 text-blue-800 border-blue-800 text-base font-medium">OT : 12h</Badge>
                </div>
            </div>
            <h2 className="text-2xl font-bold px-2.5">Detailed Salary Calculation</h2>
            <div className="rounded-md border">
            <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Earning Type</TableHead>
                    <TableHead>Formula</TableHead>
                    <TableHead>Calculation</TableHead>
                    <TableHead>Amount</TableHead>
                    <TableHead>Notes</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {salaryDetailsData.map((row, index) => (
                    <TableRow key={index}>
                        <TableCell className="font-medium">{row.type}</TableCell>
                        <TableCell className="font-medium">{row.formula}</TableCell>
                        <TableCell className="font-medium">{row.calculation}</TableCell>
                        <TableCell className="font-normal text-right">{row.amount}</TableCell>
                        <TableCell className="font-normal">{row.notes}</TableCell>
                    </TableRow>
                  ))}
                  <TableRow className="bg-muted hover:bg-muted">
                    <TableCell className="font-medium">Earning Type</TableCell>
                    <TableCell></TableCell>
                    <TableCell></TableCell>
                    <TableCell className="font-normal text-right">$21,550</TableCell>
                    <TableCell></TableCell>
                  </TableRow>
                </TableBody>
              </Table>
            </div>
          </div>
        </main>
      </div>
    </div>
  )
}
