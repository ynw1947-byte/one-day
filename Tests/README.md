# Verification plan

Run `./Tests/run.sh` from the repository root. This standalone Swift executable checks grouping and dates without Xcode. The following iOS scenarios are manual checks. Record the commit, device, OS and observed result for each run.

| Scheme | Action | Expected result |
| --- | --- | --- |
| OneDayDemo | Cold launch, tap early, then relaunch and wait | Either path opens the timeline. The profile and compose buttons respond. |
| OneDayDemo | Change language, relaunch and open Memories | Seed text follows the chosen language. Annual and monthly views remain accessible. |
| Solo | Type several paragraphs, swipe down immediately, then reopen with +. Repeat after relaunch and on two existing posts. | Text resumes in the correct editor. Published entries stay unchanged until saved. Discard and publish both clear the corresponding draft. |
| Solo | Cold launch in each Chinese font on a compact phone and with larger text | Both columns fit above the tap hint. English keeps its two lines. |
| Solo | Refresh Memories for a landscape with distant pedestrians, then a nearby group with a passerby in the background | Check for zero in the landscape and compare the group with a manual count. Record misses as well as false positives. |
| Solo | Save text only, photo only, then nine images with text. Force quit and reopen. | All three entries persist with the original photo order. |
| Solo | Edit text, cancel a deletion, then confirm deletion on a test entry | Cancel preserves the entry. Confirm removes only the chosen entry after relaunch. |
| Solo | Deny library access, then grant limited access | Journal scanning still works. Library results respect the selection and show limited access. |
| Solo | Use consented test photos of one person twice, two people together and a landscape | Check the distinct count against two. Record missed faces and erroneous merges separately. |
| Solo | Compare photos with no faces against an empty period | Zero detected faces and no photos produce different states. |
| Solo | Test offline and with unavailable iCloud images | The UI distinguishes read failures from analysis failures. No silent full-library claims. |
| Solo | Simulate a failed photo write or database save in a development build | Verify drafts and originals survive. This is an open reliability check. |

For a meaningful evaluation, keep photos private and share only aggregate results. Report how many images loaded, how many were skipped, manual and estimated distinct counts, and elapsed time. Demo landmarks and synthetic vectors cannot establish real-world accuracy.

## Optional model conversion check

[check_weights.py](check_weights.py) tests whether the parameters stored in the Core ML file preserve the original SFace descriptor direction. It reads the exported weights into a copy of the original ONNX graph, accounting for the folded final batch normalization. Both graphs run in ONNX Runtime on the same four YuNet-aligned face crops from two synthetic demo photos.

| Demo input | Cosine similarity, crop 1 | Crop 2 |
| --- | ---: | ---: |
| day-05.jpg | 0.9999982 | 0.9999979 |
| day-14.jpg | 0.9999980 | 0.9999977 |

The test requires each score to exceed 0.999. This is a conversion check only. It does not exercise Apple Vision alignment, Core ML execution, or the accuracy of matching two different photos of a person.

Download the original ONNX files from OpenCV Zoo using the download button for each model. Use [SFace 2021dec](https://github.com/opencv/opencv_zoo/blob/main/models/face_recognition_sface/face_recognition_sface_2021dec.onnx) and [YuNet 2023mar](https://github.com/opencv/opencv_zoo/blob/main/models/face_detection_yunet/face_detection_yunet_2023mar.onnx). Keep them outside the repository. From the repository root in a Python 3.12 virtual environment, run the following with your own paths.

```sh
python -m pip install coremltools==9.0 numpy==2.3.5 onnx==1.24.0 onnxruntime==1.32.0 opencv-python-headless==5.1.0.95
python Tests/check_weights.py /path/to/face_recognition_sface_2021dec.onnx /path/to/face_detection_yunet_2023mar.onnx
```
