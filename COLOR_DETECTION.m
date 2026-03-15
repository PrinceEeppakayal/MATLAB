 % Color Detection in an Image using MATLAB

% Read the input image
img = imread('peppers.png');  % Replace with your own image file
figure, imshow(img), title('Original Image');

% Convert RGB image to HSV color space
hsv_img = rgb2hsv(img);

% Extract individual H, S, and V channels
h = hsv_img(:,:,1);  % Hue
s = hsv_img(:,:,2);  % Saturation
v = hsv_img(:,:,3);  % Value

% Define thresholds for red color in HSV
% Red has hue around 0 or near 1
red_mask1 = (h >= 0) & (h <= 0.05) & (s >= 0.4) & (v >= 0.3);
red_mask2 = (h >= 0.95) & (h <= 1.0) & (s >= 0.4) & (v >= 0.3);

% Combine the two masks
red_mask = red_mask1 | red_mask2;

% Create an output image that highlights the red regions
red_detected = img;
red_detected(repmat(~red_mask, [1, 1, 3])) = 0;

% Show the detected red color regions
figure, imshow(red_detected), title('Detected Red Regions');