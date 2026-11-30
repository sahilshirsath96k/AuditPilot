
#!/bin/bash
set -Eeuo pipefail

REGION="ap-south-1"
INSTANCE_ID="i-038e036e26ae06577"
BUILD_NUMBER="${1:?Usage: deploy_remote.sh BUILD_NUMBER}"

if [[ ! "$BUILD_NUMBER" =~ ^[0-9]+$ ]]; then
    echo "ERROR: Invalid Jenkins build number."
    exit 1
fi

echo "Starting AuditPilot deployment..."
echo "EC2 instance: $INSTANCE_ID"
echo "Image build: $BUILD_NUMBER"

COMMAND_ID=$(
    aws ssm send-command \
        --instance-ids "$INSTANCE_ID" \
        --document-name "AWS-RunShellScript" \
        --comment "AuditPilot deployment build $BUILD_NUMBER" \
        --parameters "commands=sudo bash /opt/auditpilot/deploy.sh $BUILD_NUMBER" \
        --region "$REGION" \
        --query "Command.CommandId" \
        --output text
)

echo "SSM Command ID: $COMMAND_ID"
echo "Waiting for EC2 deployment..."

for attempt in $(seq 1 60); do
    STATUS=$(
        aws ssm get-command-invocation \
            --command-id "$COMMAND_ID" \
            --instance-id "$INSTANCE_ID" \
            --region "$REGION" \
            --query "Status" \
            --output text 2>/dev/null || true
    )

    case "$STATUS" in
        Success)
            echo "SUCCESS: AuditPilot deployed successfully."
            exit 0
            ;;
        Failed|Cancelled|TimedOut|Cancelling)
            echo "ERROR: Deployment failed. SSM status: $STATUS"

            aws ssm get-command-invocation \
                --command-id "$COMMAND_ID" \
                --instance-id "$INSTANCE_ID" \
                --region "$REGION" \
                --query '{Status:Status,Output:StandardOutputContent,Error:StandardErrorContent}' \
                --output json || true

            exit 1
            ;;
        *)
            echo "Deployment status: ${STATUS:-Pending} ($attempt/60)"
            sleep 5
            ;;
    esac
done

echo "ERROR: Deployment monitoring timed out."
exit 1
