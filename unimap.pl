%---UNIVERSITY NAVIGATION SYSTEM---

%---OUR MAP VISUALIZATION---

show_map :-
new(Window, picture('University Map')),
send(Window, size, size(1200, 600)),

%---NODES---  

draw_node(Window, main_gate, 50, 450),  
draw_node(Window, waiting_area, 100, 150),  
draw_node(Window, security_room_01, 200, 200),  
draw_node(Window, office, 300, 400),  
draw_node(Window, car_park_01, 400, 150),  
draw_node(Window, career_guidance, 400, 250),  
draw_node(Window, hela_bojuna, 500, 50),  
draw_node(Window, laboratories_building, 500, 550),  
draw_node(Window, staff_quarters, 600, 100),  
draw_node(Window, management_faculty, 600, 250),  
draw_node(Window, hostel_building, 700, 50),  
draw_node(Window, education_faculty, 800, 200),  
draw_node(Window, cafeteria, 750, 350),  
draw_node(Window, natural_sciences_faculty, 810, 500),  
draw_node(Window, engineering_faculty, 900, 300),  
draw_node(Window, play_ground, 1000, 100),  
draw_node(Window, library, 1000, 600),  
draw_node(Window, exit_gate, 1100, 50),  
draw_node(Window, security_room_02, 1050, 200),  
draw_node(Window, car_park_02, 1200, 350),  

%---EDGES---  

draw_edge(Window, main_gate, security_room_01),  
draw_edge(Window, main_gate, waiting_area),  
draw_edge(Window, waiting_area, security_room_01),  
draw_edge(Window, security_room_01, car_park_01),  
draw_edge(Window, security_room_01, office),  
draw_edge(Window, office, career_guidance),  
draw_edge(Window, car_park_01, career_guidance),  
draw_edge(Window, office, laboratories_building),  
draw_edge(Window, laboratories_building, management_faculty),  
draw_edge(Window, car_park_01, management_faculty),  
draw_edge(Window, car_park_01, hela_bojuna),  
draw_edge(Window, car_park_01, staff_quarters),  
draw_edge(Window, hela_bojuna, hostel_building),  
draw_edge(Window, laboratories_building, natural_sciences_faculty),  
draw_edge(Window, laboratories_building, library),  
draw_edge(Window, management_faculty, cafeteria),  
draw_edge(Window, natural_sciences_faculty, cafeteria),  
draw_edge(Window, education_faculty, cafeteria),  
draw_edge(Window, engineering_faculty, cafeteria),  
draw_edge(Window, education_faculty, play_ground),  
draw_edge(Window, staff_quarters, play_ground),  
draw_edge(Window, hostel_building, play_ground),  
draw_edge(Window, library, car_park_02),  
draw_edge(Window, engineering_faculty, car_park_02),  
draw_edge(Window, play_ground, security_room_02),  
draw_edge(Window, car_park_02, security_room_02),  
draw_edge(Window, security_room_02, exit_gate),  

send(Window, open).

draw_node(Window, Name, X, Y) :-
send(Window, display, new(C, circle(30)), point(X,Y)),
send(C, fill_pattern, colour(red)),
send(Window, display, text(Name), point(X, Y-20)),
send(C, name, Name).

draw_edge(Window, N1, N2) :-
get(Window, member, N1, C1),
get(Window, member, N2, C2),
get(C1, center, point(X1, Y1)),
get(C2, center, point(X2, Y2)),
send(Window, display, new(_, line(X1, Y1, X2, Y2))).

%---GRAPH DEFINITION---

edge(main_gate, security_room_01, 10).
edge(main_gate, waiting_area, 10).
edge(waiting_area, security_room_01, 5).
edge(security_room_01, car_park_01, 20).
edge(security_room_01, office, 20).
edge(office, career_guidance, 10).
edge(car_park_01, career_guidance, 20).
edge(car_park_01, hela_bojuna, 50).
edge(hela_bojuna, hostel_building, 250).
edge(car_park_01, staff_quarters, 100).
edge(staff_quarters, play_ground, 300).
edge(hostel_building, play_ground, 300).
edge(office, laboratories_building, 30).
edge(car_park_01, management_faculty, 100).
edge(management_faculty, cafeteria, 160).
edge(laboratories_building, management_faculty, 100).
edge(cafeteria, natural_sciences_faculty, 160).
edge(cafeteria, engineering_faculty, 200).
edge(cafeteria, education_faculty, 150).
edge(laboratories_building, natural_sciences_faculty, 100).
edge(laboratories_building, library, 400).
edge(education_faculty, play_ground, 200).
edge(library, car_park_02, 250).
edge(engineering_faculty, car_park_02, 100).
edge(play_ground, security_room_02, 30).
edge(security_room_02, car_park_02, 300).
edge(security_room_02, exit_gate, 20).

blocked(car_park_01, hela_bojuna).
blocked(hela_bojuna, hostel_building).

connected(P, Q, D) :-
edge(P, Q, D),
\+ blocked(P, Q),
\+ blocked(Q, P).

connected(P, Q, D) :-
edge(Q, P, D),
\+ blocked(P, Q),
\+ blocked(Q, P).

%---BFS-BREADTH FIRST SEARCH(shortest path by number of edges)---

bfs(Start, Goal, Path) :-
bfs_queue([[Start]], Goal, Path).

bfs_queue([[Goal|Rest]|_], Goal, Path) :-
reverse([Goal|Rest], Path).
bfs_queue([[Current|Rest]|Other], Goal, Path) :-
findall([Next, Current | Rest],
(connected(Current, Next, _),
\+ member(Next, [Current|Rest])),
NewPaths),
append(Other, NewPaths, Updated),
bfs_queue(Updated, Goal, Path).

%---DFS-DEPTH FIRST SEARCH (explore a path before backtracking)---

dfs(Start, Goal, Path) :-
dfs_stack([[Start]], Goal, Path).

dfs_stack([[Goal|Rest]|_], Goal, Path) :-
reverse([Goal|Rest], Path).
dfs_stack([[Current|Rest]|Other], Goal, Path) :-
findall([Next, Current | Rest],
(connected(Current, Next, _),
\+ member(Next, [Current|Rest])),
NewPaths),
append(NewPaths, Other, Updated),  % Stack: prepend
dfs_stack(Updated, Goal, Path).

%---PATH COST(sum distances along a path)---

path_cost([_], 0).
path_cost([A, B | T], Cost) :-
connected(A, B, W),
path_cost([B | T], Rest),
Cost is W + Rest.

%---COLLECT ALL PATHS---

all_bfs_paths(Start, Goal, Paths) :-
findall(Path, bfs(Start, Goal, Path), Paths).

all_dfs_paths(Start, Goal, Paths) :-
findall(Path, dfs(Start, Goal, Path), Paths).

%---FIND SHORTEST PATH BY DISTANCE---

shortest_path(Paths, ShortestPath, MinCost) :-
map_list_to_pairs(path_cost, Paths, Pairs),   % [(Cost, Path), ...]
keysort(Pairs, [MinCost - ShortestPath | _]). % take the least cost

%---CONVENIANCE PREDICATES---

shortest_bfs_path(Start, Goal, Path, Cost) :-
all_bfs_paths(Start, Goal, Paths),
shortest_path(Paths, Path, Cost).

shortest_dfs_path(Start, Goal, Path, Cost) :-
all_dfs_paths(Start, Goal, Paths),
shortest_path(Paths, Path, Cost).

%---COORDINATES FOR A* HEURISTIC---

place(main_gate, 50, 450).
place(waiting_area, 100, 150).
place(security_room_01, 200, 200).
place(office, 300, 400).
place(car_park_01, 400, 150).
place(career_guidance, 400, 250).
place(hela_bojuna, 500, 50).
place(laboratories_building, 500, 550).
place(staff_quarters, 600, 100).
place(management_faculty, 600, 250).
place(hostel_building, 700, 50).
place(education_faculty, 800, 200).
place(cafeteria, 750, 350).
place(natural_sciences_faculty, 810, 500).
place(engineering_faculty, 900, 300).
place(play_ground, 1000, 100).
place(library, 1000, 600).
place(exit_gate, 1100, 50).
place(security_room_02, 1050, 200).
place(car_park_02, 1200, 350).

%---HEURISTIC STRAIGHT LINE DISTANCE---

heuristic(Node, Goal, H) :-
place(Node, X1, Y1),
place(Goal, X2, Y2),
DX is X1 - X2,
DY is Y1 - Y2,
H is sqrt(DX * DX + DY * DY).

%---A* SEARCH (shortest path using actual cost and estimated cost)---

astar(Start, Goal, Path, Cost) :-
heuristic(Start, Goal, H),
astar_search([H - [Start, 0, [Start]]], Goal, RevPath, Cost),
reverse(RevPath, Path).

%---BASE CASE - REACHED GOAL---

astar_search([_ - [Goal, Cost, Path] | _], Goal, Path, Cost).

%---RECURSIVE SEARCH---

astar_search([_ - [Current, G, Path] | Rest], Goal, FinalPath, FinalCost) :-
findall(
F1 - [Next, G1, [Next | Path]],
(
connected(Current, Next, StepCost),
\+ member(Next, Path),
G1 is G + StepCost,
heuristic(Next, Goal, H),
F1 is G1 + H
),
Children
),
append(Rest, Children, OpenList),
keysort(OpenList, Sorted),
astar_search(Sorted, Goal, FinalPath, FinalCost).