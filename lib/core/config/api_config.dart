class ApiConfig {
  static const String baseUrl = 'https://mcleapi.dtl.lk/api/IMS/';

  static const String districts = '${baseUrl}ReferenceData/Districts';

  static const String cities = '${baseUrl}ReferenceData/Cities';

  static const String registerInstitute =
      '${baseUrl}Onboarding/RegisterInstitute';

  static const String login = '${baseUrl}Auth/Login';

  static const String googleLogin = '${baseUrl}Auth/GoogleLogin';

  static const String logout = '${baseUrl}Auth/Logout';

  static const String forgotpassword = '${baseUrl}Auth/ForgotPassword';
  static const String resetpassword = '${baseUrl}Auth/ResetPassword';
  // static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';
  // static const String logout = '${baseUrl}Auth/Logout';

  static const String myInstitutes = '${baseUrl}Auth/MyInstitutes';

  static const String selectInstitute = '${baseUrl}Auth/SelectInstitute';

  static const String session = '${baseUrl}Auth/Session';

  static const String uploadMyPhoto = '${baseUrl}Photo/Mine';
  //  static const String uploadProfilePhoto = '${baseUrl}Photo/Mine';

  static const String getPhoto = '${baseUrl}Photo/Get';

  static const String dashboard = '${baseUrl}Dashboard/Get';

  static const String removeProfilePhoto = '${baseUrl}Photo/RemoveMine';

  static const String createStudent = '${baseUrl}Student/Create';

  static const String studentGetById = '${baseUrl}Student/GetById';

  static const String studentUpdate = '${baseUrl}Student/Update';

  static const String studentGetAll = '${baseUrl}Student/GetAll';

  static const String teacherGetAll = '${baseUrl}Teacher/GetAll';

  static const String teacherGetById = '${baseUrl}Teacher/GetById';

  static const String teacherSearch = '${baseUrl}Teacher/Search';

  static const String teacherUpdate = '${baseUrl}Teacher/Update';

  static const String masterSubjects = '${baseUrl}ReferenceData/MasterSubjects';

  static const String gradesGetAll = '${baseUrl}ReferenceData/Grades';

  static const String createTeacher = '${baseUrl}Teacher/Create';

  static const String classCreate = '${baseUrl}Class/Create';

  static const String classGetAll = '${baseUrl}Class/GetAll';

  static const String classGetById = '${baseUrl}Class/GetById';

  static const String classCheckSchedule = '${baseUrl}Class/CheckSchedule';

  static const String classUpdate = '${baseUrl}Class/Update';

  static const String classSetStatus = '${baseUrl}Class/SetStatus';

  static const String classDelete = '${baseUrl}Class/Delete';

  static const String classAvailableHalls = '${baseUrl}Class/AvailableHalls';

  static const String classSessions = '${baseUrl}Class/Sessions';

  static const String classCancelSession = '${baseUrl}Class/CancelSession';

  static const String classSessionAvailableHalls =
      '${baseUrl}Class/SessionAvailableHalls';

  static const String classMoveSession = '${baseUrl}Class/MoveSession';

  static const String classMoveClassHall = '${baseUrl}Class/MoveClassHall';

  static const String classAssignTeacher = '${baseUrl}Class/AssignTeacher';

  static const String classRemoveTeacher = '${baseUrl}Class/RemoveTeacher';

  static const String subjectsGetAll = '${baseUrl}Academic/Subjects';

  static const String subjectGetById = '${baseUrl}Academic/Subject';

  static const String subjectCreate = '${baseUrl}Academic/CreateSubject';

  static const String subjectUpdate = '${baseUrl}Academic/UpdateSubject';

  static const String subjectDelete = '${baseUrl}Academic/DeleteSubject';

  static const String coursesGetAll = '${baseUrl}Academic/Courses';

  static const String courseGetById = '${baseUrl}Academic/Course';

  static const String courseCreate = '${baseUrl}Academic/CreateCourse';

  static const String courseUpdate = '${baseUrl}Academic/UpdateCourse';

  static const String courseDelete = '${baseUrl}Academic/DeleteCourse';

  static const String paymentPlansGetAll = '${baseUrl}PaymentPlan/GetAll';

  static const String paymentPlanGetById = '${baseUrl}PaymentPlan/GetById';

  static const String paymentPlanCreate = '${baseUrl}PaymentPlan/Create';

  static const String paymentPlanUpdate = '${baseUrl}PaymentPlan/Update';

  static const String paymentPlanDelete = '${baseUrl}PaymentPlan/Delete';

  static const String enrollmentGetAll = '${baseUrl}Enrollment/GetAll';

  static const String enrollmentGetById = '${baseUrl}Enrollment/GetById';

  static const String enroll = '${baseUrl}Enrollment/Enroll';

  static const String enrollmentChangePlan = '${baseUrl}Enrollment/ChangePlan';

  static const String enrollmentSetStatus = '${baseUrl}Enrollment/SetStatus';

  static const String enrollmentCheck = '${baseUrl}Enrollment/Check';

  static const String paymentFindStudent = '${baseUrl}Payment/FindStudent';

  static const String paymentStudentAccount =
      '${baseUrl}Payment/StudentAccount';

  static const String paymentCollect = '${baseUrl}Payment/Collect';

  static const String paymentGetAll = '${baseUrl}Payment/GetAll';

  static const String paymentGetById = '${baseUrl}Payment/GetById';

  static const String paymentDailySummary = '${baseUrl}Payment/DailySummary';

  static const String paymentOutstanding = '${baseUrl}Payment/Outstanding';

  static const String paymentWaiveFee = '${baseUrl}Payment/WaiveFee';

  static const String paymentRefunds = '${baseUrl}Payment/Refunds';

  static const String paymentRequestRefund = '${baseUrl}Payment/RequestRefund';

  static const String paymentReviewRefund = '${baseUrl}Payment/ReviewRefund';

  static const String roleGetAll = '${baseUrl}Role/GetAll';

  static const String roleGetById = '${baseUrl}Role/GetById';

  static const String roleCreate = '${baseUrl}Role/Create';

  static const String roleUpdate = '${baseUrl}Role/Update';

  static const String roleDelete = '${baseUrl}Role/Delete';

  static const String staffGetAll = '${baseUrl}Staff/GetAll';

  static const String staffGetById = '${baseUrl}Staff/GetById';

  static const String staffCreate = '${baseUrl}Staff/Create';

  static const String staffUpdate = '${baseUrl}Staff/Update';

  static const String staffSetStatus = '${baseUrl}Staff/SetStatus';

  static const String staffResetPassword = '${baseUrl}Staff/ResetPassword';

  static const String materialGetAll = '${baseUrl}Material/GetAll';

  static const String materialGetById = '${baseUrl}Material/GetById';

  static const String materialCreate = '${baseUrl}Material/Create';

  static const String materialUpdate = '${baseUrl}Material/Update';

  static const String materialDelete = '${baseUrl}Material/Delete';

  static const String materialUploadFile = '${baseUrl}Material/UploadFile';

  static const String materialRemoveFile = '${baseUrl}Material/RemoveFile';

  static const String materialDownload = '${baseUrl}Material/Download';

  static const String materialStudentMaterials =
      '${baseUrl}Material/StudentMaterials';

  static const String materialDistribute = '${baseUrl}Material/Distribute';

  static const String materialRoster = '${baseUrl}Material/Roster';

  static const String materialDistributions =
      '${baseUrl}Material/Distributions';

  static const String materialRequestReissue =
      '${baseUrl}Material/RequestReissue';

  static const String materialReviewReissue =
      '${baseUrl}Material/ReviewReissue';

  static const String materialBulkDistribute =
      '${baseUrl}Material/BulkDistribute';

  static const String materialPending = '${baseUrl}Material/Pending';

  static const String instituteUpdateCurrent =
      '${baseUrl}Institute/UpdateCurrent';

  static const String instituteBranches = '${baseUrl}Institute/Branches';

  static const String instituteAddBranch = '${baseUrl}Institute/AddBranch';

  static const String instituteUpdateBranch =
      '${baseUrl}Institute/UpdateBranch';

  static const String instituteSettings = '${baseUrl}Institute/Settings';

  static const String instituteUpdateSettings =
      '${baseUrl}Institute/UpdateSettings';

  static const String currentInstitute = '${baseUrl}Institute/Current';

  static const String attendanceScan = '${baseUrl}Attendance/Scan';

  static const String attendanceCheckIn = '${baseUrl}Attendance/CheckIn';

  static const String attendanceCheckOut = '${baseUrl}Attendance/CheckOut';

  static const String attendanceInside = '${baseUrl}Attendance/Inside';

  static const String attendanceSessions = '${baseUrl}Attendance/Sessions';

  static const String attendanceSession = '${baseUrl}Attendance/Session';

  static const String attendanceCorrect = '${baseUrl}Attendance/Correct';

  static const String attendanceCorrections =
      '${baseUrl}Attendance/Corrections';

  static const String attendanceEndClass = '${baseUrl}Attendance/EndClass';

  static const String attendanceEndClasses = '${baseUrl}Attendance/EndClasses';

  static const String attendanceHistory = '${baseUrl}Attendance/History';

  static const String studentProfileChanges =
      '${baseUrl}Student/ProfileChanges';

  static const String studentReviewProfileChange =
      '${baseUrl}Student/ReviewProfileChange';

  // Institute notifications
  static const String notifications = '${baseUrl}Portal/Notifications';

  static const String unreadCount = '${baseUrl}Portal/UnreadCount';

  static const String markRead = '${baseUrl}Portal/MarkRead';

  // Account-level notifications
  static const String myNotifications = '${baseUrl}Portal/MyNotifications';

  static const String myUnreadCount = '${baseUrl}Portal/MyUnreadCount';

  static const String myMarkRead = '${baseUrl}Portal/MyMarkRead';
}
