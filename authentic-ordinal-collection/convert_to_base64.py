#!/usr/bin/env python3
"""
Image to Base64 Converter
This helper script converts your images to base64 format for embedding in the generator
"""

import base64
import os

def convert_images_to_base64():
    """Convert images to base64 format for embedding"""
    print("🔄 Converting images to base64 format...")
    
    # Look for images in current directory or specify path
    image_extensions = ['.png', '.jpg', '.jpeg']
    images_found = []
    
    for file in os.listdir('.'):
        if any(file.lower().endswith(ext) for ext in image_extensions):
            images_found.append(file)
    
    if not images_found:
        print("❌ No images found in current directory!")
        print("💡 Place your 6 images (3 bulls + 3 bears) in the same folder as this script")
        return
    
    print(f"✅ Found {len(images_found)} images:")
    for img in images_found:
        print(f"   - {img}")
    
    print("\n🎨 Base64 encoded data (copy this to line 331+ in generate_collection.py):")
    print("=" * 80)
    print("embedded_images = {")
    
    for image_file in images_found:
        try:
            with open(image_file, 'rb') as f:
                image_data = f.read()
                base64_data = base64.b64encode(image_data).decode('utf-8')
                
                print(f'    "{image_file}": "{base64_data}",')
                
        except Exception as e:
            print(f"❌ Error converting {image_file}: {e}")
    
    print("}")
    print("=" * 80)
    print("\n✅ Copy the above data and paste it into generate_collection.py at line 331+")
    print("   Replace the empty embedded_images = {} with the data above")

if __name__ == "__main__":
    convert_images_to_base64()
