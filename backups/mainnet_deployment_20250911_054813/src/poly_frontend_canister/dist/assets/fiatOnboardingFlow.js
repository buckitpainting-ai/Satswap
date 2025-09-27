/**
 * ZenFiat Multi-Step Onboarding Flow
 * Complete KYC and payment setup within Polyglot.fi interface
 * Users never leave our branded experience
 */

class ZenFiatOnboarding {
  constructor() {
    this.currentStep = 1;
    this.maxSteps = 6;
    this.userData = {};
    this.documents = {};
    this.verificationStatus = 'pending';
  }

  /**
   * Initialize onboarding flow
   */
  async startOnboarding(initialData = {}) {
    this.userData = { ...initialData };
    this.createOnboardingModal();
    this.showStep(1);
  }

  /**
   * Create the main onboarding modal
   */
  createOnboardingModal() {
    // Remove existing modal if present
    const existing = document.getElementById('zen-onboarding-modal');
    if (existing) existing.remove();

    const modal = document.createElement('div');
    modal.id = 'zen-onboarding-modal';
    modal.className = 'zen-modal-overlay active';
    modal.innerHTML = `
      <div class="zen-modal zen-onboarding-modal">
        <div class="zen-modal-header">
          <h2>
            <span class="zen-icon">🚀</span>
            Complete Your ZenFiat Setup
          </h2>
          <div class="onboarding-progress">
            <div class="progress-bar">
              <div class="progress-fill" style="width: ${(this.currentStep / this.maxSteps) * 100}%"></div>
            </div>
            <span class="progress-text">Step ${this.currentStep} of ${this.maxSteps}</span>
          </div>
          <button class="zen-modal-close" onclick="zenFiatOnboarding.closeOnboarding()">×</button>
        </div>
        
        <div class="zen-modal-body" id="onboarding-content">
          <!-- Dynamic step content loaded here -->
        </div>
        
        <div class="zen-modal-footer">
          <button class="zen-btn zen-btn-secondary" id="prev-btn" onclick="zenFiatOnboarding.previousStep()" style="display: none;">
            Previous
          </button>
          <button class="zen-btn zen-btn-primary" id="next-btn" onclick="zenFiatOnboarding.nextStep()">
            Continue
          </button>
        </div>
      </div>
    `;

    document.body.appendChild(modal);
  }

  /**
   * Show specific onboarding step
   */
  showStep(stepNumber) {
    this.currentStep = stepNumber;
    this.updateProgressBar();
    
    const content = document.getElementById('onboarding-content');
    const prevBtn = document.getElementById('prev-btn');
    const nextBtn = document.getElementById('next-btn');

    // Show/hide navigation buttons
    prevBtn.style.display = stepNumber > 1 ? 'block' : 'none';
    
    switch (stepNumber) {
      case 1:
        content.innerHTML = this.getStep1Content(); // Email & Phone
        break;
      case 2:
        content.innerHTML = this.getStep2Content(); // Personal Information
        break;
      case 3:
        content.innerHTML = this.getStep3Content(); // Address Information
        break;
      case 4:
        content.innerHTML = this.getStep4Content(); // Identity Verification
        break;
      case 5:
        content.innerHTML = this.getStep5Content(); // Payment Method Setup
        break;
      case 6:
        content.innerHTML = this.getStep6Content(); // Verification Status
        break;
    }

    this.updateButtonText(stepNumber);
  }

  /**
   * Step 1: Email and Phone Verification
   */
  getStep1Content() {
    return `
      <div class="onboarding-step">
        <h3>Let's Start With Your Contact Information</h3>
        <p>We'll use this to keep you updated on your transactions and account security.</p>
        
        <div class="zen-form-group">
          <label for="user-email">Email Address</label>
          <input 
            type="email" 
            id="user-email" 
            class="zen-input" 
            placeholder="your@email.com"
            value="${this.userData.email || ''}"
            required
          >
          <small class="form-hint">We'll send transaction confirmations here</small>
        </div>
        
        <div class="zen-form-group">
          <label for="user-phone">Phone Number</label>
          <div class="phone-input-group">
            <select id="country-code" class="zen-select country-code">
              <option value="+1">🇺🇸 +1</option>
              <option value="+44">🇬🇧 +44</option>
              <option value="+49">🇩🇪 +49</option>
              <option value="+33">🇫🇷 +33</option>
              <option value="+34">🇪🇸 +34</option>
              <option value="+39">🇮🇹 +39</option>
              <option value="+1">🇨🇦 +1</option>
              <option value="+61">🇦🇺 +61</option>
            </select>
            <input 
              type="tel" 
              id="user-phone" 
              class="zen-input phone-number" 
              placeholder="123-456-7890"
              value="${this.userData.phone || ''}"
              required
            >
          </div>
          <small class="form-hint">For SMS verification and important alerts</small>
        </div>
        
        <div class="security-note">
          <div class="security-icon">🔐</div>
          <div class="security-text">
            <strong>Your Privacy Matters</strong>
            <p>Your information is encrypted and only used for transaction processing and compliance.</p>
          </div>
        </div>
      </div>
    `;
  }

  /**
   * Step 2: Personal Information
   */
  getStep2Content() {
    return `
      <div class="onboarding-step">
        <h3>Personal Information</h3>
        <p>This information helps us comply with financial regulations and keep your account secure.</p>
        
        <div class="form-row">
          <div class="zen-form-group">
            <label for="first-name">First Name</label>
            <input 
              type="text" 
              id="first-name" 
              class="zen-input" 
              placeholder="John"
              value="${this.userData.firstName || ''}"
              required
            >
          </div>
          
          <div class="zen-form-group">
            <label for="last-name">Last Name</label>
            <input 
              type="text" 
              id="last-name" 
              class="zen-input" 
              placeholder="Doe"
              value="${this.userData.lastName || ''}"
              required
            >
          </div>
        </div>
        
        <div class="zen-form-group">
          <label for="date-of-birth">Date of Birth</label>
          <input 
            type="date" 
            id="date-of-birth" 
            class="zen-input" 
            value="${this.userData.dateOfBirth || ''}"
            required
          >
          <small class="form-hint">Must be 18 years or older</small>
        </div>
        
        <div class="zen-form-group">
          <label for="nationality">Nationality</label>
          <select id="nationality" class="zen-select" required>
            <option value="">Select your country</option>
            <option value="US">🇺🇸 United States</option>
            <option value="GB">🇬🇧 United Kingdom</option>
            <option value="CA">🇨🇦 Canada</option>
            <option value="DE">🇩🇪 Germany</option>
            <option value="FR">🇫🇷 France</option>
            <option value="AU">🇦🇺 Australia</option>
            <option value="JP">🇯🇵 Japan</option>
            <!-- Add more countries as needed -->
          </select>
        </div>
      </div>
    `;
  }

  /**
   * Step 3: Address Information
   */
  getStep3Content() {
    return `
      <div class="onboarding-step">
        <h3>Address Information</h3>
        <p>We need your current address for identity verification and compliance.</p>
        
        <div class="zen-form-group">
          <label for="street-address">Street Address</label>
          <input 
            type="text" 
            id="street-address" 
            class="zen-input" 
            placeholder="123 Main Street"
            value="${this.userData.streetAddress || ''}"
            required
          >
        </div>
        
        <div class="form-row">
          <div class="zen-form-group">
            <label for="city">City</label>
            <input 
              type="text" 
              id="city" 
              class="zen-input" 
              placeholder="New York"
              value="${this.userData.city || ''}"
              required
            >
          </div>
          
          <div class="zen-form-group">
            <label for="state">State/Province</label>
            <input 
              type="text" 
              id="state" 
              class="zen-input" 
              placeholder="NY"
              value="${this.userData.state || ''}"
              required
            >
          </div>
        </div>
        
        <div class="form-row">
          <div class="zen-form-group">
            <label for="postal-code">Postal Code</label>
            <input 
              type="text" 
              id="postal-code" 
              class="zen-input" 
              placeholder="10001"
              value="${this.userData.postalCode || ''}"
              required
            >
          </div>
          
          <div class="zen-form-group">
            <label for="country">Country</label>
            <select id="country" class="zen-select" required>
              <option value="">Select country</option>
              <option value="US">🇺🇸 United States</option>
              <option value="GB">🇬🇧 United Kingdom</option>
              <option value="CA">🇨🇦 Canada</option>
              <!-- Add more countries -->
            </select>
          </div>
        </div>
      </div>
    `;
  }

  /**
   * Step 4: Identity Verification
   */
  getStep4Content() {
    return `
      <div class="onboarding-step">
        <h3>Identity Verification</h3>
        <p>Upload a government-issued ID to verify your identity. This keeps your account secure.</p>
        
        <div class="document-upload-section">
          <div class="document-type-selector">
            <h4>Choose Document Type</h4>
            <div class="document-options">
              <label class="document-option">
                <input type="radio" name="doc-type" value="passport" />
                <div class="option-content">
                  <div class="option-icon">📘</div>
                  <span>Passport</span>
                </div>
              </label>
              
              <label class="document-option">
                <input type="radio" name="doc-type" value="drivers-license" />
                <div class="option-content">
                  <div class="option-icon">🪪</div>
                  <span>Driver's License</span>
                </div>
              </label>
              
              <label class="document-option">
                <input type="radio" name="doc-type" value="national-id" />
                <div class="option-content">
                  <div class="option-icon">🆔</div>
                  <span>National ID</span>
                </div>
              </label>
            </div>
          </div>
          
          <div class="upload-area" id="document-upload">
            <div class="upload-placeholder">
              <div class="upload-icon">📁</div>
              <p><strong>Click to upload</strong> or drag and drop</p>
              <p class="upload-hint">PNG, JPG up to 10MB</p>
            </div>
            <input type="file" id="id-document" accept=".png,.jpg,.jpeg,.pdf" style="display: none;" />
          </div>
          
          <div class="verification-tips">
            <h5>📋 Tips for best results:</h5>
            <ul>
              <li>Use good lighting and avoid shadows</li>
              <li>Make sure all text is clearly visible</li>
              <li>Include the entire document in frame</li>
              <li>Avoid glare or reflections</li>
            </ul>
          </div>
        </div>
      </div>
    `;
  }

  /**
   * Step 5: Payment Method Setup
   */
  getStep5Content() {
    return `
      <div class="onboarding-step">
        <h3>Add Payment Method</h3>
        <p>Choose how you'd like to fund your crypto purchases.</p>
        
        <div class="payment-methods">
          <label class="payment-method">
            <input type="radio" name="payment-method" value="bank-account" />
            <div class="method-content">
              <div class="method-icon">🏦</div>
              <div class="method-details">
                <h4>Bank Account</h4>
                <p>Lower fees, ACH transfer (3-5 days)</p>
                <span class="fee-badge">0.5% fee</span>
              </div>
            </div>
          </label>
          
          <label class="payment-method">
            <input type="radio" name="payment-method" value="debit-card" />
            <div class="method-content">
              <div class="method-icon">💳</div>
              <div class="method-details">
                <h4>Debit Card</h4>
                <p>Instant purchase, higher fees</p>
                <span class="fee-badge">2.99% fee</span>
              </div>
            </div>
          </label>
          
          <label class="payment-method">
            <input type="radio" name="payment-method" value="wire-transfer" />
            <div class="method-content">
              <div class="method-icon">🏛️</div>
              <div class="method-details">
                <h4>Wire Transfer</h4>
                <p>Large amounts, 1-2 business days</p>
                <span class="fee-badge">$15 flat fee</span>
              </div>
            </div>
          </label>
        </div>
        
        <div class="fee-breakdown" style="display: none;" id="fee-breakdown">
          <h4>Total Fee Structure:</h4>
          <div class="fee-item">
            <span>Payment Processing</span>
            <span id="payment-fee">-</span>
          </div>
          <div class="fee-item">
            <span>ZenFiat Service Fee</span>
            <span>0.75%</span>
          </div>
          <div class="fee-item total">
            <span>Total Fees</span>
            <span id="total-fees">-</span>
          </div>
        </div>
      </div>
    `;
  }

  /**
   * Step 6: Verification Status
   */
  getStep6Content() {
    return `
      <div class="onboarding-step verification-status">
        <div class="status-icon">
          ${this.verificationStatus === 'approved' ? '✅' : 
            this.verificationStatus === 'pending' ? '⏳' : '❌'}
        </div>
        
        <h3>Account Verification ${this.verificationStatus === 'approved' ? 'Complete!' : 'In Progress'}</h3>
        
        ${this.verificationStatus === 'approved' ? `
          <p>🎉 Congratulations! Your ZenFiat account is fully verified and ready to use.</p>
          
          <div class="account-limits">
            <h4>Your Account Limits:</h4>
            <div class="limit-item">
              <span>Daily Buy Limit:</span>
              <span>$10,000</span>
            </div>
            <div class="limit-item">
              <span>Monthly Buy Limit:</span>
              <span>$50,000</span>
            </div>
          </div>
          
          <div class="next-steps">
            <h4>🚀 What's Next:</h4>
            <ul>
              <li>Start buying crypto instantly</li>
              <li>Access all ZenSwap features</li>
              <li>Track transactions in ZenWallet</li>
            </ul>
          </div>
        ` : `
          <p>We're reviewing your information. This usually takes 1-3 business days.</p>
          
          <div class="verification-steps">
            <div class="step-item completed">
              <span class="step-icon">✅</span>
              <span>Personal information submitted</span>
            </div>
            <div class="step-item completed">
              <span class="step-icon">✅</span>
              <span>Identity document uploaded</span>
            </div>
            <div class="step-item pending">
              <span class="step-icon">⏳</span>
              <span>Manual review in progress</span>
            </div>
            <div class="step-item pending">
              <span class="step-icon">⏳</span>
              <span>Account approval</span>
            </div>
          </div>
          
          <div class="contact-support">
            <p>Questions? <a href="mailto:support@polyglot.btc">Contact our support team</a></p>
          </div>
        `}
      </div>
    `;
  }

  /**
   * Handle next step navigation
   */
  async nextStep() {
    // Validate current step
    if (!await this.validateCurrentStep()) {
      return;
    }
    
    // Save current step data
    await this.saveStepData();
    
    if (this.currentStep < this.maxSteps) {
      this.showStep(this.currentStep + 1);
    } else {
      this.completeOnboarding();
    }
  }

  /**
   * Handle previous step navigation
   */
  previousStep() {
    if (this.currentStep > 1) {
      this.showStep(this.currentStep - 1);
    }
  }

  /**
   * Validate current step data
   */
  async validateCurrentStep() {
    const step = this.currentStep;
    
    switch (step) {
      case 1:
        return this.validateStep1();
      case 2:
        return this.validateStep2();
      case 3:
        return this.validateStep3();
      case 4:
        return this.validateStep4();
      case 5:
        return this.validateStep5();
      default:
        return true;
    }
  }

  /**
   * Update progress bar
   */
  updateProgressBar() {
    const progressFill = document.querySelector('.progress-fill');
    const progressText = document.querySelector('.progress-text');
    
    if (progressFill) {
      progressFill.style.width = `${(this.currentStep / this.maxSteps) * 100}%`;
    }
    
    if (progressText) {
      progressText.textContent = `Step ${this.currentStep} of ${this.maxSteps}`;
    }
  }

  /**
   * Update button text based on step
   */
  updateButtonText(step) {
    const nextBtn = document.getElementById('next-btn');
    
    if (step === this.maxSteps) {
      nextBtn.textContent = 'Complete Setup';
    } else if (step === 4) {
      nextBtn.textContent = 'Verify Identity';
    } else if (step === 5) {
      nextBtn.textContent = 'Add Payment Method';
    } else {
      nextBtn.textContent = 'Continue';
    }
  }

  /**
   * Save step data to backend
   */
  async saveStepData() {
    try {
      // Implement API call to save user data
      console.log('Saving step data:', this.userData);
    } catch (error) {
      console.error('Failed to save step data:', error);
    }
  }

  /**
   * Complete onboarding process
   */
  async completeOnboarding() {
    try {
      // Submit final data to backend
      await this.submitOnboardingData();
      
      // Show success message
      this.showSuccessMessage();
      
      // Close modal after delay
      setTimeout(() => {
        this.closeOnboarding();
      }, 3000);
      
    } catch (error) {
      console.error('Failed to complete onboarding:', error);
      this.showErrorMessage('Failed to complete setup. Please try again.');
    }
  }

  /**
   * Close onboarding modal
   */
  closeOnboarding() {
    const modal = document.getElementById('zen-onboarding-modal');
    if (modal) {
      modal.remove();
    }
  }

  /**
   * Show success message
   */
  showSuccessMessage() {
    // Implementation for success notification
    if (window.zenNotifications) {
      zenNotifications.show('🎉 Account setup complete! You can now buy crypto with ZenFiat.', 'success');
    }
  }

  /**
   * Show error message
   */
  showErrorMessage(message) {
    if (window.zenNotifications) {
      zenNotifications.show(message, 'error');
    }
  }
}

// Initialize global onboarding instance
window.zenFiatOnboarding = new ZenFiatOnboarding();
