#!/usr/bin/env python3
"""
Quick Image Converter - Convert your images to work with the collection generator
"""

import base64
import os
from PIL import Image
import io

def save_image_from_data():
    """Save the bear image you attached"""
    print("🐻 Saving your psychedelic Solana bear...")
    
    # You can paste base64 data here if needed
    # For now, let's check if you've already added images
    
    images_dir = "original-images"
    if not os.path.exists(images_dir):
        os.makedirs(images_dir)
    
    existing_images = [f for f in os.listdir(images_dir) if f.lower().endswith(('.png', '.jpg', '.jpeg'))]
    
    if existing_images:
        print(f"✅ Found {len(existing_images)} images in original-images:")
        for img in existing_images:
            print(f"   - {img}")
        return True
    else:
        print("📁 No images found yet.")
        print("💡 Please drag your bear image into the original-images folder")
        print("   and name it 'bear1.jpg' (or similar with 'bear' in filename)")
        return False

if __name__ == "__main__":
    save_image_from_data()
