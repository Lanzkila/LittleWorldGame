using UnityEngine;

namespace LittleWorld.Player
{
    [RequireComponent(typeof(CharacterController))]
    public sealed class ThirdPersonPlayerController : MonoBehaviour
    {
        [Header("Movement")]
        [SerializeField] private float moveSpeed = 5.5f;
        [SerializeField] private float acceleration = 18f;
        [SerializeField] private float gravity = 18f;
        [SerializeField] private float fallRecoveryHeight = -8f;

        [Header("Camera")]
        [SerializeField] private float mouseSensitivity = 2.4f;
        [SerializeField] private float touchSensitivity = 0.12f;
        [SerializeField] private float minimumPitch = -72f;
        [SerializeField] private float maximumPitch = -10f;
        [SerializeField] private float cameraDistance = 5f;
        [SerializeField] private float cameraFollowSpeed = 12f;

        private CharacterController characterController;
        private Transform cameraPivot;
        private Camera followCamera;
        private Vector3 spawnPosition;
        private Vector3 horizontalVelocity;
        private float verticalVelocity;
        private float yaw;
        private float pitch = -18f;
        private Vector2 joystickValue;
        private int joystickFingerId = -1;
        private int lookFingerId = -1;
        private Vector2 joystickOrigin;
        private Vector3 lastSafePosition;
        private bool inputEnabled = true;

        public void Configure(Camera camera, Transform pivot, Vector3 initialPosition)
        {
            followCamera = camera;
            cameraPivot = pivot;
            spawnPosition = initialPosition;
            lastSafePosition = initialPosition;
            transform.position = initialPosition;
            yaw = transform.eulerAngles.y;
        }

        private void Awake()
        {
            characterController = GetComponent<CharacterController>();
            if (characterController == null)
            {
                enabled = false;
                Debug.LogError("ThirdPersonPlayerController requires a CharacterController.");
                return;
            }

            characterController.height = 1.8f;
            characterController.radius = 0.35f;
            characterController.center = new Vector3(0f, 0.9f, 0f);
            characterController.stepOffset = 0.35f;
            characterController.slopeLimit = 48f;
            characterController.minMoveDistance = 0.001f;
        }

        private void Update()
        {
            if (!inputEnabled || characterController == null || followCamera == null || cameraPivot == null)
            {
                return;
            }

            ReadLookInput();
            UpdateCamera();
            MovePlayer();

            if (transform.position.y < fallRecoveryHeight)
            {
                RecoverFromFall();
            }

            if (characterController.isGrounded && transform.position.y > -1f)
            {
                lastSafePosition = transform.position;
            }
        }

        public void SetInputEnabled(bool value)
        {
            inputEnabled = value;
            if (!value)
            {
                joystickValue = Vector2.zero;
                horizontalVelocity = Vector3.zero;
                joystickFingerId = -1;
                lookFingerId = -1;
            }
        }

        private void ReadLookInput()
        {
            if (!Application.isMobilePlatform)
            {
                if (Input.GetMouseButton(1))
                {
                    yaw += Input.GetAxis("Mouse X") * mouseSensitivity;
                    pitch -= Input.GetAxis("Mouse Y") * mouseSensitivity;
                }
                return;
            }

            for (int index = 0; index < Input.touchCount; index++)
            {
                Touch touch = Input.GetTouch(index);
                if (touch.phase == TouchPhase.Began)
                {
                    if (touch.position.x < Screen.width * 0.38f &&
                        touch.position.y < Screen.height * 0.62f &&
                        joystickFingerId == -1)
                    {
                        joystickFingerId = touch.fingerId;
                        joystickOrigin = touch.position;
                        joystickValue = Vector2.zero;
                    }
                    else if (touch.position.x >= Screen.width * 0.38f && lookFingerId == -1)
                    {
                        lookFingerId = touch.fingerId;
                    }
                }
                else if (touch.fingerId == joystickFingerId)
                {
                    if (touch.phase == TouchPhase.Moved || touch.phase == TouchPhase.Stationary)
                    {
                        Vector2 offset = (touch.position - joystickOrigin) / 90f;
                        joystickValue = Vector2.ClampMagnitude(offset, 1f);
                    }
                    else if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                    {
                        joystickFingerId = -1;
                        joystickValue = Vector2.zero;
                    }
                }
                else if (touch.fingerId == lookFingerId)
                {
                    if (touch.phase == TouchPhase.Moved)
                    {
                        yaw += touch.deltaPosition.x * touchSensitivity;
                        pitch -= touch.deltaPosition.y * touchSensitivity;
                    }
                    else if (touch.phase == TouchPhase.Ended || touch.phase == TouchPhase.Canceled)
                    {
                        lookFingerId = -1;
                    }
                }
            }
        }

        private void UpdateCamera()
        {
            pitch = Mathf.Clamp(pitch, minimumPitch, maximumPitch);
            cameraPivot.rotation = Quaternion.Euler(pitch, yaw, 0f);

            Vector3 desiredPosition = cameraPivot.position - cameraPivot.forward * cameraDistance;
            followCamera.transform.position = Vector3.Lerp(
                followCamera.transform.position,
                desiredPosition,
                Time.deltaTime * cameraFollowSpeed
            );
            followCamera.transform.rotation = cameraPivot.rotation;
        }

        private void MovePlayer()
        {
            Vector2 input = Application.isMobilePlatform
                ? joystickValue
                : new Vector2(Input.GetAxisRaw("Horizontal"), Input.GetAxisRaw("Vertical"));

            input = Vector2.ClampMagnitude(input, 1f);
            Vector3 cameraForward = followCamera.transform.forward;
            Vector3 cameraRight = followCamera.transform.right;
            cameraForward.y = 0f;
            cameraRight.y = 0f;
            cameraForward.Normalize();
            cameraRight.Normalize();

            Vector3 direction = cameraRight * input.x + cameraForward * input.y;
            if (direction.sqrMagnitude > 0.001f)
            {
                direction.Normalize();
                Vector3 targetVelocity = direction * moveSpeed;
                horizontalVelocity = Vector3.MoveTowards(
                    horizontalVelocity,
                    targetVelocity,
                    acceleration * Time.deltaTime
                );

                Quaternion targetRotation = Quaternion.LookRotation(direction, Vector3.up);
                transform.rotation = Quaternion.Slerp(
                    transform.rotation,
                    targetRotation,
                    Time.deltaTime * 10f
                );
            }
            else
            {
                horizontalVelocity = Vector3.MoveTowards(
                    horizontalVelocity,
                    Vector3.zero,
                    acceleration * Time.deltaTime
                );
            }

            if (characterController.isGrounded && verticalVelocity < 0f)
            {
                verticalVelocity = -1f;
            }
            else
            {
                verticalVelocity -= gravity * Time.deltaTime;
            }

            Vector3 velocity = horizontalVelocity + Vector3.up * verticalVelocity;
            characterController.Move(velocity * Time.deltaTime);
        }

        private void RecoverFromFall()
        {
            characterController.enabled = false;
            transform.position = IsValidPosition(lastSafePosition) ? lastSafePosition : spawnPosition;
            characterController.enabled = true;
            horizontalVelocity = Vector3.zero;
            verticalVelocity = 0f;
        }

        private static bool IsValidPosition(Vector3 position)
        {
            return !float.IsNaN(position.x) && !float.IsInfinity(position.x) &&
                   !float.IsNaN(position.y) && !float.IsInfinity(position.y) &&
                   !float.IsNaN(position.z) && !float.IsInfinity(position.z);
        }

        private void OnGUI()
        {
            if (!Application.isMobilePlatform || !inputEnabled)
            {
                return;
            }

            Rect pad = new Rect(22f, Screen.height - 184f, 170f, 150f);
            GUI.Box(pad, "MOVE");
            GUI.Label(new Rect(pad.x + 48f, pad.y + 32f, 76f, 24f), "▲");
            GUI.Label(new Rect(pad.x + 18f, pad.y + 73f, 45f, 24f), "◀");
            GUI.Label(new Rect(pad.x + 75f, pad.y + 73f, 45f, 24f), "●");
            GUI.Label(new Rect(pad.x + 126f, pad.y + 73f, 35f, 24f), "▶");
            GUI.Label(new Rect(pad.x + 48f, pad.y + 105f, 76f, 24f), "▼");
        }
    }
}
