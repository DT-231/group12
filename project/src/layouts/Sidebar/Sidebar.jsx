import {
  BellRing,
  Building,
  Cake,
  CalendarOff,
  Gift,
  GalleryVerticalEnd,
  Receipt,
  Trophy,
  Users,
  AlertTriangle,
} from "lucide-react";
import {
  Accordion,
  AccordionContent,
  AccordionItem,
  AccordionTrigger,
} from "@/components/ui/accordion";
import { Button } from "@/components/ui/button";
import { Link, useLocation } from "react-router-dom";

const Sidebar = () => {
  const location = useLocation();

  return (
    <div className="flex h-full flex-col">
      <div className="flex h-16 items-center border-b p-2">
        <div className="flex items-center gap-2 rounded-md p-2">
          <div className="flex h-8 w-8 items-center justify-center rounded-lg bg-primary text-primary-foreground">
            <GalleryVerticalEnd className="h-4 w-4" />
          </div>
          <div className="flex flex-col items-center justify-center">
            <span className="text-sm font-semibold text-foreground">Hr and Pr</span>
            <span className="text-xs text-foreground">System</span>
          </div>
        </div>
      </div>
      <nav className="flex flex-col gap-1 p-2 py-2">
        <Button variant="ghost" className="w-full justify-start">
          Dashboard
        </Button>
        <Link to="/">
          <Button 
            variant={location.pathname === "/" ? "default" : "ghost"} 
            className="w-full justify-start"
          >
            <Users className="mr-2 h-4 w-4" />
            Employees
          </Button>
        </Link>
        <Link to="/departments">
          <Button 
            variant={location.pathname === "/departments" ? "default" : "ghost"} 
            className="w-full justify-start"
          >
            <Building className="mr-2 h-4 w-4" />
            Departments
          </Button>
        </Link>
        <Link to="/salaries">
          <Button 
            variant={location.pathname === "/salaries" ? "default" : "ghost"} 
            className="w-full justify-start"
          >
            <Receipt className="mr-2 h-4 w-4" />
            Salaries
          </Button>
        </Link>
        <Link to="/vacation-days">
          <Button 
            variant={location.pathname === "/vacation-days" ? "default" : "ghost"} 
            className="w-full justify-start"
          >
            <CalendarOff className="mr-2 h-4 w-4" />
            Vacation Days
          </Button>
        </Link>
        <Link to="/benefits">
          <Button 
            variant={location.pathname === "/benefits" ? "default" : "ghost"} 
            className="w-full justify-start"
          >
            <Gift className="mr-2 h-4 w-4" />
            Benefits
          </Button>
        </Link>
      </nav>
      <div className="px-2">
        <Accordion type="single" collapsible defaultValue="item-1">
          <AccordionItem value="item-1" className="border-b-0">
            <AccordionTrigger className="h-8 rounded-md px-2 py-2 text-sm font-medium hover:no-underline">
              <div className="flex items-center gap-2">
                <BellRing className="h-4 w-4" />
                <span>Notifications</span>
              </div>
            </AccordionTrigger>
            <AccordionContent className="ml-3.5 mr-3.5 py-0.5">
              <div className="flex flex-col border-l pl-2.5">
                <Button variant="ghost" size="sm" className="h-8 w-full justify-start gap-2 px-2">
                  <Cake className="h-4 w-4" /> Birthdays
                </Button>
                <Button variant="ghost" size="sm" className="h-8 w-full justify-start gap-2 px-2">
                  <Trophy className="h-4 w-4" /> Work Anniversaries
                </Button>
                <Button variant="ghost" size="sm" className="h-8 w-full justify-start gap-2 px-2">
                  <AlertTriangle className="h-4 w-4" /> Leave Day Exceeded
                </Button>
              </div>
            </AccordionContent>
          </AccordionItem>
        </Accordion>
      </div>
    </div>
  );
};

export default Sidebar;
