import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Users, Calendar, MapPin, Clock } from "lucide-react";
import { Badge } from "@/components/ui/badge";

export default function Dashboard() {
  // Mock data - will be replaced with API calls
  const stats = [
    {
      title: "Active Shifts Today",
      value: "12",
      icon: Calendar,
      color: "text-primary",
      trend: "+3 from yesterday",
    },
    {
      title: "On-Duty Employees",
      value: "28",
      icon: Users,
      color: "text-success",
      trend: "84% capacity",
    },
    {
      title: "Active Locations",
      value: "5",
      icon: MapPin,
      color: "text-accent",
      trend: "All operational",
    },
    {
      title: "Hours Scheduled",
      value: "96",
      icon: Clock,
      color: "text-warning",
      trend: "This week",
    },
  ];

  const todayShifts = [
    {
      id: 1,
      location: "Downtown Office",
      time: "09:00 - 17:00",
      assignedUsers: 6,
      status: "active",
    },
    {
      id: 2,
      location: "Westside Branch",
      time: "10:00 - 18:00",
      assignedUsers: 4,
      status: "active",
    },
    {
      id: 3,
      location: "North Hub",
      time: "14:00 - 22:00",
      assignedUsers: 5,
      status: "upcoming",
    },
  ];

  const getStatusColor = (status: string) => {
    switch (status) {
      case "active":
        return "bg-success/10 text-success border-success/20";
      case "upcoming":
        return "bg-warning/10 text-warning border-warning/20";
      default:
        return "bg-muted/10 text-muted-foreground border-border";
    }
  };

  return (
    <div className="space-y-6 animate-in">
      <div>
        <h1 className="text-3xl font-bold tracking-tight">Dashboard</h1>
        <p className="text-muted-foreground mt-1">
          Welcome back. Here's what's happening today.
        </p>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
        {stats.map((stat) => (
          <Card key={stat.title} className="glass hover-lift">
            <CardHeader className="flex flex-row items-center justify-between pb-2">
              <CardTitle className="text-sm font-medium text-muted-foreground">
                {stat.title}
              </CardTitle>
              <stat.icon className={`h-4 w-4 ${stat.color}`} />
            </CardHeader>
            <CardContent>
              <div className="text-3xl font-bold">{stat.value}</div>
              <p className="text-xs text-muted-foreground mt-1">{stat.trend}</p>
            </CardContent>
          </Card>
        ))}
      </div>

      <Card className="glass">
        <CardHeader>
          <CardTitle>Today's Shifts</CardTitle>
        </CardHeader>
        <CardContent>
          <div className="space-y-4">
            {todayShifts.map((shift) => (
              <div
                key={shift.id}
                className="flex items-center justify-between p-4 rounded-lg border glass-strong hover-lift"
              >
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <h3 className="font-semibold">{shift.location}</h3>
                    <Badge
                      variant="outline"
                      className={getStatusColor(shift.status)}
                    >
                      {shift.status}
                    </Badge>
                  </div>
                  <div className="flex items-center gap-4 text-sm text-muted-foreground">
                    <span className="flex items-center gap-1">
                      <Clock className="h-3 w-3" />
                      {shift.time}
                    </span>
                    <span className="flex items-center gap-1">
                      <Users className="h-3 w-3" />
                      {shift.assignedUsers} assigned
                    </span>
                  </div>
                </div>
              </div>
            ))}
          </div>
        </CardContent>
      </Card>
    </div>
  );
}
