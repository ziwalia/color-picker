"""
Generate ICO file for Color Picker
Requires: pip install Pillow
"""
from PIL import Image, ImageDraw
import os
import sys

def create_icon():
    """Create icon.ico with multiple sizes"""
    print("Creating Color Picker icon...")

    # All required sizes for Windows ICO
    sizes = [(16, 16), (32, 32), (48, 48), (64, 64), (128, 128), (256, 256)]

    # Create PNG files for each size
    png_files = []

    for size in sizes:
        img = Image.new('RGBA', size, (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        w, h = size
        scale = w / 256.0

        # Draw background circle
        margin = int(w * 0.05)
        draw.ellipse([margin, margin, w - margin, h - margin],
                    fill=(37, 99, 235, 255),
                    outline=(30, 64, 175, 255),
                    width=max(1, int(w / 64)))

        # Draw eyedropper (rotated 45 degrees)
        center_x, center_y = w // 2, h // 2

        # Simplified eyedropper
        dropper_w = int(30 * scale)
        dropper_h = int(80 * scale)
        dropper_x = center_x - dropper_w // 2
        dropper_y = center_y - dropper_h // 2

        # Draw dropper body
        draw.rectangle([dropper_x, dropper_y, dropper_x + dropper_w, dropper_y + dropper_h],
                      fill=(55, 65, 81, 255),
                      outline=(31, 41, 55, 255),
                      width=max(1, int(w / 128)))

        # Draw dropper tip
        tip_w = int(14 * scale)
        tip_h = int(30 * scale)
        tip_x = center_x - tip_w // 2
        tip_y = dropper_y + dropper_h

        draw.polygon([
            (tip_x, tip_y),
            (tip_x + tip_w, tip_y),
            (center_x, tip_y + tip_h)
        ], fill=(55, 65, 81, 255), outline=(31, 41, 55, 255))

        # Color stripe in middle
        stripe_margin = int(8 * scale)
        stripe_w = dropper_w - stripe_margin * 2
        stripe_h = int(50 * scale)
        stripe_x = dropper_x + stripe_margin
        stripe_y = dropper_y + int(10 * scale)

        # Rainbow colors
        colors = [(239, 68, 68), (234, 179, 8), (34, 197, 94), (59, 130, 246)]
        color_h = stripe_h // len(colors)

        for i, color in enumerate(colors):
            draw.rectangle([stripe_x, stripe_y + i * color_h,
                          stripe_x + stripe_w, stripe_y + (i + 1) * color_h],
                         fill=color)

        # Save PNG
        png_file = f'icon_{size[0]}x{size[1]}.png'
        img.save(png_file)
        png_files.append(png_file)
        print(f"  Created: {png_file}")

    # Create ICO file
    print("\nCreating icon.ico...")

    # Open the largest image
    img = Image.open('icon_256x256.png')

    # Save as ICO with all sizes
    img.save('111.ico', format='ICO', sizes=sizes)

    # Clean up PNG files
    for png_file in png_files:
        os.remove(png_file)

    print("\n[OK] Icon created: icon.ico")
    print("\nNext step:")
    print("  Run: build_with_icon.bat")

if __name__ == '__main__':
    try:
        create_icon()
    except ImportError as e:
        print("Error: Required library not found")
        print("\nPlease install Pillow:")
        print("  pip install Pillow")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
