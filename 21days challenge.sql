CREATE DATABASE hospital
CHARACTER SET utf8mb4
COLLATE utf8mb4_general_ci;



use hospital


##SQL Fundamentals (SELECT, WHERE, ORDER BY, LIMIT)
 

###Question: List all unique hospital services available in the hospital.
#DAY 1
select distinct service from patients ;

###Question: Find all patients admitted to 'Surgery' service with a satisfaction score below 70, showing their patient_id, name, age, and satisfaction score.
#DAY 2
select name,age,service,satisfaction
from patients 
where service = 'surgery'  and  satisfaction < 70 ;


/**Question: Retrieve the top 5 weeks with the highest patient refusals across all services, showing week, service, patients_refused, and patients_request.
   Sort by patients_refused in descending order.**/
#DAY 3
select top 5 
week,service,patients_request,patients_refused 
from services_weekly
order by patients_refused desc

/** Question: Find the 3rd to 7th highest patient satisfaction scores from the patients table, showing patient_id, name, service, and satisfaction. 
    Display only these 5 records. **/
#DAY 4 
select patient_id,name,age,service,satisfaction
from patients
order by satisfaction desc
limit 5 offset 2 ;


###Aggregation & Grouping (COUNT, SUM, AVG, GROUP BY, HAVING)


/**Question: Calculate the total number of patients admitted, total patients refused, and the average patient satisfaction across all services and weeks. 
   Round the average satisfaction to 2 decimal places./
# DAY 5
select 
sum(patients_admitted) as total_patientsadmitted ,
sum(patients_refused) as total_patientsrefused,
round(avg(patient_satisfaction),2) as AveragePatientsSatisfaction
from services_weekly;
 
 
 /**Question: For each hospital service, calculate the total number of patients admitted, total patients refused and 
   the admission rate (percentage of requests that were admitted). Order by admission rate descending.**/
 # DAY 6 
  select service ,
 sum(patients_admitted) as Total_patientsadmitted ,
 sum(patients_refused) as Total_patientsrefused,
 round(avg(patients_admitted),2) Admission_Rate ,
 round(avg(patient_satisfaction),2) as AveragePatientsSatisfaction
 from services_weekly
 group by service ;
 

/**Question: Identify services that refused more than 100 patients in total and had an average patient satisfaction below 80. 
   Show service name, total refused, and average satisfaction.**/
 # DAY 7 
 select service ,
 sum(patients_refused) as Total_patientsrefused,
 round(avg(patient_satisfaction),2) as AveragePatientsSatisfaction
 from services_weekly
 group by service
 having Total_patientsrefused > 100 and AveragePatientsSatisfaction < 80 ;
 
 
 /**Question: Create a patient summary that shows patient_id, full name in uppercase, service in lowercase, age category (if age >= 65 then 'Senior', if age >= 18 then 'Adult', else 'Minor'), and name length. 
    Only show patients whose name length is greater than 10 characters.**/
 # DAY 8 
 select 
 patient_id ,
 upper(name),
 lower(service),
 length(name),
 age,
 case 
 when age >= 65 then 'Senior'
 when age >= 18 then 'Adult'
 else 'Minor'
 end as age_category 
from patients
where length(name) > 10  


/**Question: Calculate the average length of stay (in days) for each service, showing only services where the average stay is more than 7 days.
  Also show the count of patients and order by average stay descending.**/
# DAY 9
select service,
avg(datediff(departure_date,arrival_date)) as days ,
count(patient_id) PatientCount
from patients
group by service
having avg(datediff(departure_date,arrival_date)) > 7 
order by avg(datediff(departure_date,arrival_date)) desc ;


### Conditional Logic (CASE, DISTINCT, NULL Handling)

/**Question: Create a service performance report showing service name, total patients admitted, and a performance category based on the following: 
'Excellent' if avg satisfaction >= 85, 'Good' if >= 75, 'Fair' if >= 65, otherwise 'Needs Improvement'. Order by average satisfaction descending.**/
# DAY 10 
select 
service,
sum(patients_admitted) TotalPatients,
Avg(patient_satisfaction)  AvgSatisfaction,
case 
  when avg(patient_satisfaction) >= 85 then 'Excellent'
  when avg(patient_satisfaction) >= 75 then 'Good'
  when avg(patient_satisfaction) >= 65 then 'Fair'
else 'Needs improvement'
end PerformanceCategory 
from services_weekly
group by service 
order by PerformanceCategory  desc


/**Question: Find all unique combinations of service and event type from the services_weekly table where events are not null or none, 
along with the count of occurrences for each combination. Order by count descending.**/
# DAY 11
select  distinct service , event,
count(event) as Occurance 
from services_weekly
where  event != 'none' 
group by service,event
order by Occurance desc

/**Question: Analyze the event impact by comparing weeks with events vs weeks without events. Show: event status ('With Event' or 'No Event'), count of weeks, 
	average patient satisfaction, and average staff morale. 
	Order by average patient satisfaction descending.**/
# DAY 12
select 
count(week) WeekCount,
round(avg(patient_satisfaction),2)as AvgSatisfaction,
round(avg(staff_morale),2)as AvgStaffMorale,
case 
 when event= 'none' then 'NoEvent' 
 else 'WithEvent'
 end as EventStatus
from services_weekly
group by EventStatus
order by AvgSatisfaction desc


###Combining Tables (INNER JOIN, LEFT JOIN, Multiple Joins)

/**Question: Create a comprehensive report showing patient_id, patient name, age, service, and the total number of staff members available in their service. Only include patients from services that have more than 5 staff members. 
   Order by number of staff descending, then by patient name.**/
# DAY 13 
select 
p.patient_id,p.name,p.age,p.service,
count(s.staff_id) TotalStaff
from patients p
inner join staff s 
on p.service = s.service
group by p.patient_id,p.name,p.age,p.service
having count(s.staff_id) > 5 
order by TotalStaff desc ,p.name 


/**Question: Create a staff utilisation report showing all staff members (staff_id, staff_name, role, service) and the count of weeks they were present (from staff_schedule).
 Include staff members even if they have no schedule records. Order by weeks present descending.**/
# DAY 14 
select 
s.staff_id,s.staff_name,s.role,s.service,
sum(case when present = 1 then 1 else 0 end )TotalWeekPresent
from staff s 
left join staff_schedule ss
on s.staff_id = ss.staff_id
group by s.service,s.staff_id,s.staff_name,s.role
order by TotalWeekPresent desc


/**Question: Create a comprehensive service analysis report for week 20 showing: service name, total patients admitted that week, total patients refused,
   average patient satisfaction, count of staff assigned to service, and count of staff present that week.
   Order by patients admitted descending.**/
# DAY 15 
select 
sw.service as  ServiceName,
sum(sw.patients_admitted) TotalPatientsAdmitted,
sum(sw.patients_refused) TotalPatientsRefused,
round(Avg(sw.Patient_satisfaction),2) AvgPatientsSatisfcation,
count(ss.staff_id) TotalStaffAssigned,
sum(case when ss.present = 1 then 1 else 0 end) StaffPresentWeek  
from services_weekly sw 
left join staff_schedule ss 
on sw.service = ss.service and  ss.week = sw.week 
where sw.week = 20 
group by sw.service
order by TotalPatientsAdmitted desc

### Advanced Queries (Subqueries, UNION)

/**Question: Find all patients who were admitted to services that had at least one week where patients were refused 
   AND the average patient satisfaction for that service was below the overall hospital average satisfaction.
    Show patient_id, name, service, and their personal satisfaction score.**/
# DAY 16
select 
patient_id,name,service,satisfaction 
from patients p 
where service in 
				(select service
				from services_weekly 
				group by service 
				having avg(patient_satisfaction) < (select round(avg(patient_satisfaction),2) from services_weekly )
				and sum(patients_refused) > 0)
                
                
                
                
/**Question: Create a report showing each service with: service name, total patients admitted, the difference between their total admissions and 
the average admissions across all services, and a rank indicator ('Above Average', 'Average', 'Below Average').
 Order by total patients admitted descending.**/              
# DAY 17 
select 
service,
sum(patients_admitted) ToTalAdmission,
round(Avg(Patients_admitted),2) AvgAdmission,
sum(patients_admitted)-(select round(avg(TotalPatientsAdmitted),2)
                       from (select sum(patients_admitted) TotalPatientsAdmitted 
						from services_weekly group by service ) t) Differnce,
case when(sum(patients_admitted)-(select round(avg(TotalPatientsAdmitted),2)
                       from (select sum(patients_admitted) TotalPatientsAdmitted 
						from services_weekly group by service ) t)) >0 then 'Above Average'
	when (sum(patients_admitted)-(select round(avg(TotalPatientsAdmitted),2)
                       from (select sum(patients_admitted) TotalPatientsAdmitted 
						from services_weekly group by service ) t))< 0 then 'Below Average'
	else 'Average'
    end  as RankIndicator
from services_weekly
group by service
order by sum(patients_admitted) desc

/**Question: Create a comprehensive personnel and patient list showing: identifier (patient_id or staff_id), full name, type ('Patient' or 'Staff'), and associated service. 
Include only those in 'surgery' or 'emergency' services. Order by type, then service, then name.**/
# DAY 18 
select 
Patient_id as Patient_id_Staff_id,
name full_name ,
'Patient' as type,
service
from Patients
where service = 'emergency' or service = 'surgery'
union all
select 
staff_id,
staff_name  full_name ,
'staff' as type ,
service
from staff
where service = 'emergency' or service = 'surgery'
order by type,service,full_name 

##Analytical Functions (Window Functions)


/**Question: For each service, rank the weeks by patient satisfaction score (highest first). Show service, week, patient_satisfaction, patients_admitted,
 and the rank. Include only the top 3 weeks per service.**/
# 	DAY 19
select * from 
            (select 
			service,
			week,
			patient_satisfaction,
			patients_admitted,
			rank()over(partition by service order by patient_satisfaction desc) as the_rank
			from services_weekly)t
	where the_rank < 4 

/**Question: Create a trend analysis showing for each service and week: week number, patients_admitted, running total of patients admitted (cumulative), 3-week moving average of patient satisfaction (current week and 2 prior weeks), and 
the difference between current week admissions and the service average. Filter for weeks 10-20 only.**/
# DAY 20
select 
week,
service,
patients_admitted,
sum(patients_admitted)over(partition by service order by week) as RunningTotal,
round(avg(patient_satisfaction)over(partition by service order by week rows between 2 preceding and current row),2) as 3WeekMovingAverage,
patients_admitted-round(avg(patients_admitted)over(partition by service),2) as Difference
from services_weekly
where week between 10 and 20


##Query Organisation (CTEs)
/**Question: Create a comprehensive hospital performance dashboard using CTEs. 
   Calculate: 1) Service-level metrics (total admissions, refusals, avg satisfaction), 
              2) Staff metrics per service (total staff, avg weeks present),
              3) Patient demographics per service (avg age, count). Then combine all three CTEs to create a final report showing service name, all calculated metrics, and 
                 an overall performance score (weighted average of admission rate and satisfaction). Order by performance score descending.**/
# DAY 21
with cte_ServiceLevelMetrics as
(
	select 
	service,
	sum(Patients_admitted) as TotalAdmissions,
	sum(Patients_refused) as TotalRefusal,
	round(Avg(Patient_satisfaction),2) as AvgPatientSatisfaction
	from services_weekly 
	group by service
),
StaffMetrics as 
(
	select
	service,
    staff_id,
	count(*) as WeeksPresent
	from staff_schedule
    where present = 1
	group by service,staff_id
),
StaffSummary as
(
 select 
 service,
 count(staff_id) as TotalStaff,
 round(avg(WeeksPresent),2) as AvgWeeksPresent
 from StaffMetrics
 group by service
),
PatientsDemographic as
(
  select 
  service,
  count(Patient_id) as TotalPatients ,
  round(avg(age),2) as AverageAge 
  from patients 
  group by service 
)
select 
cslm.service,
cslm.TotalAdmissions,
cslm.TotalRefusal,
cslm.AvgPatientSatisfaction,
ss.TotalStaff,
ss.AvgWeeksPresent,
pd.TotalPatients,
pd.AverageAge,
round((cslm.TotalAdmissions/(cslm.TotalAdmissions+cslm.TotalRefusal) *0.30) + (cslm.AvgPatientSatisfaction * 0.70),2) OverallPerformance
from cte_ServiceLevelMetrics cslm
join StaffSummary ss
on cslm.service = ss.service
join PatientsDemographic pd
on cslm.service= pd.service
order by OverallPerformance desc



cslm.TotalAdmissions/(cslm.TotalAdmissions+cslm.TotalRefusal) AdmissionRate,
cslm.AvgPatientSatisfaction SatisfactionScore,




