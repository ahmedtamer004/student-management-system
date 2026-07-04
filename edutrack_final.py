import tkinter as tk
import customtkinter as ctk
from tkinter import ttk, messagebox
import pyodbc 
from reportlab.pdfgen import canvas
from datetime import datetime
import os

# ==========================================================
# DATABASE CONFIGURATION
# ==========================================================
DB_CONFIG = {
    "server": "MSI\\SQLEXPRESS", 
    "database": "edutrack"        
}

class EduTrackAdmin(ctk.CTk):
    def __init__(self):
        super().__init__()

        self.title("EduTrack Admin System")
        self.geometry("1100x750")
        self.configure(fg_color="#F0F2F5")

        # Main Layout Frames
        self.setup_header()
        
        self.main_container = ctk.CTkFrame(self, fg_color="transparent")
        self.main_container.pack(fill="both", expand=True, padx=20, pady=20)

        self.setup_left_panel()
        self.setup_right_panel()
        
        # Initialize Data from SQL
        self.refresh_course_list()

    def get_db_connection(self):
        """Creates a connection to the SQL Server database."""
        try:
            conn_str = f"DRIVER={{SQL Server}};SERVER={DB_CONFIG['server']};DATABASE={DB_CONFIG['database']};Trusted_Connection=yes;"
            return pyodbc.connect(conn_str)
        except Exception as e:
            messagebox.showerror("Database Error", f"Connection failed: {e}")
            return None

    def setup_header(self):
        self.header = ctk.CTkFrame(self, height=60, fg_color="white", corner_radius=0)
        self.header.pack(side="top", fill="x")
        ctk.CTkLabel(self.header, text="EduTrack | ADMIN SYSTEM", 
                    font=("Arial", 22, "bold"), text_color="#2980B9").pack(side="left", padx=20)

    def setup_left_panel(self):
        """Sidebar with buttons and course selection."""
        self.left_panel = ctk.CTkFrame(self.main_container, width=250, fg_color="white", corner_radius=15)
        self.left_panel.pack(side="left", fill="y", padx=(0, 20))
        self.left_panel.pack_propagate(False)

        # Control Buttons
        ctk.CTkButton(self.left_panel, text="Add Student", command=self.clear_form, 
                     fg_color="#3498DB").pack(pady=(30, 10), padx=20, fill="x")
        
        ctk.CTkButton(self.left_panel, text="Remove Student", command=self.delete_student, 
                     fg_color="#E74C3C", hover_color="#C0392B").pack(pady=10, padx=20, fill="x")

        # Course Selector (Dropdown)
        ctk.CTkLabel(self.left_panel, text="Filter by Course", font=("Arial", 12, "bold")).pack(pady=(30, 5))
        self.course_dropdown = ctk.CTkOptionMenu(self.left_panel, values=["Select Course"], 
                                                command=self.load_students_by_course)
        self.course_dropdown.pack(pady=10, padx=20, fill="x")

        # Bottom Action
        ctk.CTkButton(self.left_panel, text="Generate PDF Report", command=self.generate_report, 
                     fg_color="#27AE60", hover_color="#219150").pack(side="bottom", pady=30, padx=20, fill="x")

    def setup_right_panel(self):
        """Input form and student table."""
        self.right_panel = ctk.CTkFrame(self.main_container, fg_color="white", corner_radius=15)
        self.right_panel.pack(side="right", fill="both", expand=True)

        # --- FORM AREA ---
        self.form_frame = ctk.CTkFrame(self.right_panel, fg_color="transparent")
        self.form_frame.pack(fill="x", padx=30, pady=30)

        ctk.CTkLabel(self.form_frame, text="Student Details", font=("Arial", 18, "bold")).grid(row=0, column=0, columnspan=2, pady=(0, 20), sticky="w")

        # Student ID
        ctk.CTkLabel(self.form_frame, text="Student ID:").grid(row=1, column=0, sticky="w", pady=5)
        self.entry_id = ctk.CTkEntry(self.form_frame, width=300)
        self.entry_id.grid(row=1, column=1, pady=5, padx=10)

        # Name
        ctk.CTkLabel(self.form_frame, text="Full Name:").grid(row=2, column=0, sticky="w", pady=5)
        self.entry_name = ctk.CTkEntry(self.form_frame, width=300)
        self.entry_name.grid(row=2, column=1, pady=5, padx=10)

        # Major
        ctk.CTkLabel(self.form_frame, text="Major:").grid(row=3, column=0, sticky="w", pady=5)
        self.entry_major = ctk.CTkEntry(self.form_frame, width=300)
        self.entry_major.grid(row=3, column=1, pady=5, padx=10)

        # Save Button
        self.save_btn = ctk.CTkButton(self.form_frame, text="Save Student to SQL", command=self.save_student_db)
        self.save_btn.grid(row=4, column=1, pady=20, sticky="e")

        # --- TABLE AREA ---
        self.tree = ttk.Treeview(self.right_panel, columns=("ID", "Name", "Major"), show="headings")
        self.tree.heading("ID", text="Student ID")
        self.tree.heading("Name", text="Full Name")
        self.tree.heading("Major", text="Major")
        self.tree.column("ID", width=100)
        self.tree.pack(fill="both", expand=True, padx=20, pady=20)

    # ==========================================================
    # LOGIC & DATABASE OPERATIONS
    # ==========================================================
    def refresh_course_list(self):
        """Fetches all courses from SQL to populate dropdown."""
        conn = self.get_db_connection()
        if conn:
            cursor = conn.cursor()
            cursor.execute("SELECT Title FROM Course")
            courses = [row[0] for row in cursor.fetchall()]
            if courses:
                self.course_dropdown.configure(values=courses)
            conn.close()

    def load_students_by_course(self, course_title):
        """Filters students based on course selection."""
        for item in self.tree.get_children(): 
            self.tree.delete(item)
            
        conn = self.get_db_connection()
        if conn:
            cursor = conn.cursor()
            query = """
                SELECT S.StudentId, S.Name, S.Major 
                FROM Student S
                JOIN Enrollment E ON S.StudentId = E.StudentId
                JOIN Course C ON E.CourseID = C.CourseID
                WHERE C.Title = ?
            """
            cursor.execute(query, (course_title,))
            for row in cursor.fetchall():
                self.tree.insert("", "end", values=(row[0], row[1], row[2]))
            conn.close()

    def save_student_db(self):
        """Inserts or Updates student record in SQL."""
        sid = self.entry_id.get()
        name = self.entry_name.get()
        major = self.entry_major.get()

        if not sid or not name:
            messagebox.showwarning("Input Error", "Student ID and Name are required.")
            return

        conn = self.get_db_connection()
        if conn:
            cursor = conn.cursor()
            try:
                # Update if exists, else insert
                cursor.execute("""
                    IF EXISTS(SELECT 1 FROM Student WHERE StudentId=?)
                        UPDATE Student SET Name=?, Major=? WHERE StudentId=?
                    ELSE
                        INSERT INTO Student (StudentId, Name, Major) VALUES (?, ?, ?)
                """, (sid, name, major, sid, sid, name, major))
                conn.commit()
                messagebox.showinfo("Success", f"Student {name} record handled.")
                if self.course_dropdown.get() != "Select Course":
                    self.load_students_by_course(self.course_dropdown.get())
            except Exception as e:
                messagebox.showerror("SQL Error", str(e))
            finally:
                conn.close()

    def delete_student(self):
        """Deletes the selected student from SQL."""
        selected = self.tree.selection()
        if not selected:
            messagebox.showwarning("Selection", "Please select a student from the list.")
            return
        
        student_id = self.tree.item(selected[0])['values'][0]
        if messagebox.askyesno("Confirm", f"Delete Student ID {student_id}?"):
            conn = self.get_db_connection()
            if conn:
                cursor = conn.cursor()
                cursor.execute("DELETE FROM Student WHERE StudentId = ?", (student_id,))
                conn.commit()
                conn.close()
                self.load_students_by_course(self.course_dropdown.get())

    def generate_report(self):
        """Generates a PDF report of the current table view."""
        course = self.course_dropdown.get()
        if course == "Select Course":
            messagebox.showwarning("Report Error", "Please select a course first.")
            return

        filename = f"Report_{course.replace(' ', '_')}.pdf"
        c = canvas.Canvas(filename)
        c.setFont("Helvetica-Bold", 16)
        c.drawString(50, 800, f"Class Enrollment Report: {course}")
        c.setFont("Helvetica", 10)
        c.drawString(50, 785, f"Date: {datetime.now().strftime('%Y-%m-%d %H:%M')}")
        
        y = 750
        c.setFont("Helvetica-Bold", 12)
        c.drawString(50, y, "ID")
        c.drawString(150, y, "Student Name")
        c.drawString(400, y, "Major")
        c.line(50, y-5, 550, y-5)
        
        y -= 25
        c.setFont("Helvetica", 11)
        for child in self.tree.get_children():
            row = self.tree.item(child)['values']
            c.drawString(50, y, str(row[0]))
            c.drawString(150, y, str(row[1]))
            c.drawString(400, y, str(row[2]))
            y -= 20
        
        c.save()
        messagebox.showinfo("Success", f"Report generated: {filename}")

    def clear_form(self):
        self.entry_id.delete(0, tk.END)
        self.entry_name.delete(0, tk.END)
        self.entry_major.delete(0, tk.END)
        self.entry_id.focus()

if __name__ == "__main__":
    app = EduTrackAdmin()
    app.mainloop()
