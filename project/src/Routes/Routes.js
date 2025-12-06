import EmployeesDashboard from "@/Pages/Employees/Employees"
import DepartmentDashboard from "@/Pages/Departments/Departments"
import BenefitsPage from "@/Pages/Benefits/Benefits"
import VacationDaysPage from "@/Pages/VacationDays/Vacation"
import SalariesPage from "@/Pages/Salaries/Salaries"
import Login from "@/Pages/Login/Login"

const publicRoutes  = [
    { path: "/", component: EmployeesDashboard },
    { path: "/departments", component: DepartmentDashboard },
    { path: "/benefits", component: BenefitsPage },
    { path: "/vacation-days", component: VacationDaysPage },
    { path: "/salaries", component: SalariesPage },
    // Login disabled - all routes are public
    // { path: "/auth/login", component: Login, layout: null },
]

export {publicRoutes}
