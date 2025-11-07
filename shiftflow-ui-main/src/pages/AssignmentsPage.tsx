import { useState, useEffect } from "react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";
import { Label } from "@/components/ui/label";
import { UserPlus, Check, X, Loader2 } from "lucide-react";
import { toast } from "sonner";
import { apiService } from "@/services/api";

interface Assignment {
  id: number;
  user_id: number;
  shift_id: number;
  status: string;
  user_name?: string;
  shift_start_time?: string;
  shift_end_time?: string;
  shift_location_name?: string;
  created_at: string;
  updated_at: string;
}

interface User {
  id: number;
  name: string;
  email: string;
}

interface Shift {
  id: number;
  location_name?: string;
  start_time: string;
  end_time: string;
}

export default function AssignmentsPage() {
  const [assignments, setAssignments] = useState<Assignment[]>([]);
  const [users, setUsers] = useState<User[]>([]);
  const [shifts, setShifts] = useState<Shift[]>([]);
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  
  const [formData, setFormData] = useState({
    user_id: "",
    shift_id: "",
  });

  useEffect(() => {
    loadAssignments();
    loadUsers();
    loadShifts();
  }, []);

  const loadAssignments = async () => {
    setLoading(true);
    const response = await apiService.getAssignments();
    if (response.error) {
      toast.error(`Failed to load assignments: ${response.error}`);
    } else {
      setAssignments(response.data || []);
    }
    setLoading(false);
  };

  const loadUsers = async () => {
    const response = await apiService.getUsers();
    if (response.error) {
      toast.error(`Failed to load users: ${response.error}`);
    } else {
      setUsers(response.data || []);
    }
  };

  const loadShifts = async () => {
    const response = await apiService.getShifts();
    if (response.error) {
      toast.error(`Failed to load shifts: ${response.error}`);
    } else {
      setShifts(response.data || []);
    }
  };

  const handleStatusChange = async (id: number, status: string) => {
    const response = await apiService.updateAssignment(id, { status });
    if (response.error) {
      toast.error(`Failed to update assignment: ${response.error}`);
    } else {
      toast.success(`Assignment ${status}`);
      loadAssignments();
    }
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!formData.user_id || !formData.shift_id) {
      toast.error("Please select both user and shift");
      return;
    }

    setSubmitting(true);
    const response = await apiService.createAssignment({
      user_id: parseInt(formData.user_id),
      shift_id: parseInt(formData.shift_id),
      status: "pending",
    });

    if (response.error) {
      toast.error(`Failed to create assignment: ${response.error}`);
    } else {
      toast.success("Assignment created successfully");
      setFormData({ user_id: "", shift_id: "" });
      loadAssignments();
    }
    setSubmitting(false);
  };

  const getStatusColor = (status: string) => {
    switch (status?.toLowerCase()) {
      case "assigned":
        return "bg-success/10 text-success border-success/20";
      case "pending":
        return "bg-warning/10 text-warning border-warning/20";
      case "declined":
        return "bg-destructive/10 text-destructive border-destructive/20";
      default:
        return "bg-muted/10 text-muted-foreground border-border";
    }
  };

  const formatTime = (dateString?: string) => {
    if (!dateString) return "";
    const date = new Date(dateString);
    return date.toLocaleTimeString("en-US", { hour: "2-digit", minute: "2-digit" });
  };

  return (
    <div className="space-y-6 animate-in">
      <div>
        <h1 className="text-3xl font-bold tracking-tight">Shift Assignments</h1>
        <p className="text-muted-foreground mt-1">
          Assign employees to shifts and manage their status
        </p>
      </div>

      <div className="grid gap-6 md:grid-cols-[400px_1fr]">
        <Card className="glass h-fit">
          <CardHeader>
            <CardTitle className="flex items-center gap-2">
              <UserPlus className="h-5 w-5" />
              New Assignment
            </CardTitle>
          </CardHeader>
          <CardContent className="space-y-4">
            <form onSubmit={handleSubmit} className="space-y-4">
              <div className="space-y-2">
                <Label>Select User</Label>
                <Select
                  value={formData.user_id}
                  onValueChange={(value) => setFormData({ ...formData, user_id: value })}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Choose an employee" />
                  </SelectTrigger>
                  <SelectContent>
                    {users.map((user) => (
                      <SelectItem key={user.id} value={user.id.toString()}>
                        {user.name}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>

              <div className="space-y-2">
                <Label>Select Shift</Label>
                <Select
                  value={formData.shift_id}
                  onValueChange={(value) => setFormData({ ...formData, shift_id: value })}
                >
                  <SelectTrigger>
                    <SelectValue placeholder="Choose a shift" />
                  </SelectTrigger>
                  <SelectContent>
                    {shifts.map((shift) => (
                      <SelectItem key={shift.id} value={shift.id.toString()}>
                        {shift.location_name || "Unknown"} - {formatTime(shift.start_time)} - {formatTime(shift.end_time)}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>

              <Button
                type="submit"
                className="w-full hover-glow"
                disabled={submitting}
              >
                {submitting ? (
                  <>
                    <Loader2 className="mr-2 h-4 w-4 animate-spin" />
                    Creating...
                  </>
                ) : (
                  "Create Assignment"
                )}
              </Button>
            </form>
          </CardContent>
        </Card>

        <Card className="glass">
          <CardHeader>
            <CardTitle>Active Assignments</CardTitle>
          </CardHeader>
          <CardContent>
            {loading ? (
              <div className="flex justify-center items-center py-8">
                <Loader2 className="h-8 w-8 animate-spin text-muted-foreground" />
              </div>
            ) : (
              <div className="space-y-3">
                {assignments.length === 0 ? (
                  <p className="text-muted-foreground text-center py-4">
                    No assignments found
                  </p>
                ) : (
                  assignments.map((assignment) => (
                    <div
                      key={assignment.id}
                      className="p-4 rounded-lg border glass-strong hover-lift"
                    >
                      <div className="flex items-start justify-between mb-3">
                        <div className="space-y-1">
                          <h3 className="font-semibold">{assignment.user_name || "Unknown User"}</h3>
                          <p className="text-sm text-muted-foreground">
                            {assignment.shift_location_name || "Unknown Location"}
                          </p>
                          <p className="text-sm text-muted-foreground">
                            {formatTime(assignment.shift_start_time)} - {formatTime(assignment.shift_end_time)}
                          </p>
                        </div>
                        <Badge
                          variant="outline"
                          className={getStatusColor(assignment.status)}
                        >
                          {assignment.status || "pending"}
                        </Badge>
                      </div>

                      {assignment.status === "pending" && (
                        <div className="flex gap-2">
                          <Button
                            size="sm"
                            variant="outline"
                            className="flex-1 border-success/20 text-success hover:bg-success/10"
                            onClick={() => handleStatusChange(assignment.id, "assigned")}
                          >
                            <Check className="h-4 w-4 mr-1" />
                            Approve
                          </Button>
                          <Button
                            size="sm"
                            variant="outline"
                            className="flex-1 border-destructive/20 text-destructive hover:bg-destructive/10"
                            onClick={() => handleStatusChange(assignment.id, "declined")}
                          >
                            <X className="h-4 w-4 mr-1" />
                            Decline
                          </Button>
                        </div>
                      )}
                    </div>
                  ))
                )}
              </div>
            )}
          </CardContent>
        </Card>
      </div>
    </div>
  );
}
