clc
clear
close all 

% Load XYZ coordinates from text file
filename = 'left.xyz'; % Replace with your filename
points = load(filename);

% Check if the file has three columns
if size(points, 2) ~= 3
    error('Input file must contain three columns (x, y, z coordinates).');
end

% Perform Delaunay triangulation
tri = delaunay(points(:,1), points(:,2), points(:,3));

% Create an STL file
stlFilename = 'left.stl';
fid = fopen(stlFilename, 'w');

% Write STL header
fprintf(fid, 'solid MATLAB\n');

% Loop through each triangle and write to the STL file
for i = 1:size(tri, 1)
    % Get vertex indices for the triangle
    v1 = points(tri(i, 1), :);
    v2 = points(tri(i, 2), :);
    v3 = points(tri(i, 3), :);
    
    % Calculate the normal vector
    normal = cross(v2 - v1, v3 - v1);
    normal = normal / norm(normal); % Normalize the vector
    
    % Write the facet
    fprintf(fid, 'facet normal %.6f %.6f %.6f\n', normal);
    fprintf(fid, '  outer loop\n');
    fprintf(fid, '    vertex %.6f %.6f %.6f\n', v1);
    fprintf(fid, '    vertex %.6f %.6f %.6f\n', v2);
    fprintf(fid, '    vertex %.6f %.6f %.6f\n', v3);
    fprintf(fid, '  endloop\n');
    fprintf(fid, 'endfacet\n');
end

% Write STL footer
fprintf(fid, 'endsolid MATLAB\n');
fclose(fid);

disp(['STL file created: ', stlFilename]);
