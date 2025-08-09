# Data Flow Diagram

```mermaid
sequenceDiagram
    participant AzureDevOps
    participant BuildAgent
    participant SecurityEngine
    participant AIProcessor
    participant Jira
    
    AzureDevOps->>BuildAgent: Trigger Pipeline
    BuildAgent->>SecurityEngine: Send Code Changes
    SecurityEngine->>SecurityEngine: Apply Redaction
    alt Cloud Mode
        SecurityEngine->>AIProcessor: Send to Gemini
    else Hybrid Mode
        SecurityEngine->>AIProcessor: Classify Changes
        AIProcessor->>Gemini: Non-sensitive
        AIProcessor->>OnPremLLM: Sensitive
    else On-Prem Mode
        SecurityEngine->>OnPremLLM: Process Locally
    end
    AIProcessor->>Jira: Validate Requirements
    AIProcessor->>AzureDevOps: Post Results
```