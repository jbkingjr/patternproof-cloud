import os
from locust import FastHttpUser, task, between

SAMPLE_PATTERN = {
    "name": "Week 6 Synthetic Load Test",
    "rows": [
        {
            "number": 1,
            "stitches": ["sc", "sc", "sc"],
            "declaredCount": 3
        },
        {
            "number": 2,
            "stitches": ["hdc", "hdc", "hdc"],
            "declaredCount": 3
        }
    ]
}

class PatternProofUser(FastHttpUser):
    wait_time = between(1, 3)
    insecure = False

    def on_start(self):
        self.auth_headers = {
            "Authorization": "Bearer " + os.environ["PATTERNPROOF_TOKEN"]
        }

    @task(1)
    def health_check(self):
        self.client.get(
            "/api/health",
            headers=self.auth_headers
        )

    @task(4)
    def validate_pattern(self):
        with self.client.post(
            "/api/validate",
            json=SAMPLE_PATTERN,
            headers=self.auth_headers,
            catch_response=True
        ) as response:
            if response.status_code == 200:
                try:
                    if response.json().get("status") != "pass":
                        response.failure("Pattern validation failed")
                except ValueError:
                    response.failure("Invalid JSON response")
