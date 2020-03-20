### Git Repositories and Branches
In this class, all work is done out of the [vip repository](https://github.gatech.edu/llerner3/vip). Clone the repository with the following command:
```
git clone git@github.gatech.edu:/llerner3/vip.git
```
This will create a folder in your current directory titled 'vip' and then download all files from the repository, if you have uploaded an SSH key to Georgia Tech's GitHub server.

When using git, the concept of branches is important to keep in mind. Branches are different working versions of a project's code base. Code which has passed increasing levels of verification works its way up from temporary working branches to release-ready branches via pull requests.

For this semester, we will be working out of the [VIP_Fall2016](https://github.gatech.edu/llerner3/vip/tree/VIP_Fall2016) branch. However, when you first clone the repository you will be working in the master branch by default. To change to the current working branch, issue the following terminal command:
```
git checkout VIP_Fall2016
```

Now, consider a situation where you want to implement a feature called 'super-enhance' into the release version. You would start out by creating and switching to a new branch named after your feature.
```
git checkout -b super-enhance
```
Now you are free to modify the code as needed to implement and test your feature. When your feature is fully tested and all changes have been committed, it should be merged back into the main working branch then deleted.
```
git checkout VIP_Fall2016
git merge super-enhance
git branch -d super-enhance
```
Finally, the VIP_Fall2016 branch should be committed to the remote with '''git push origin VIP_Fall2016'''. Your new feature is now integrated with the current working branch. Say you're really excited about this and want your teammate to take a look at the new code. Other subscribers to the repository can download this change to their local copy of the repository with the following commands:
```
git pull origin VIP_Fall2016
```
[[images/git-logistics.png]]

__NOTE__: Students will only work out of the VIP_[SemesterYear] branch. The 'master' branch will always remain in a state of 'deployment-ready.' If Mom and Pop's R&D Department want us to deploy a node, we only have to clone the most recent master branch and build it.

The master branch will of course be updated; however, instead of directly pushing to the master branch, students will create a 'pull request' through github, which notifies the admins on the access control list (Dr. Lerner, Mike, and Jay) that there are new features/fixes/what have you ready to be merged into the master branch. Those with access will carefully merge in the VIP_Fall2016 branch, testing to make sure nothing is broken or incongruous with the current deployment. Team leads will have the responsibility of making sure the VIP_Fall2016 branch is in a non-broken state that is worthy of being merged when the time comes.

### Issues
We use [GitHub's issue tracking](https://github.gatech.edu/llerner3/vip/issues) as our primary method of communication for working on the project. Making use of this system demonstrates active involvement in the project. Good issue writeups are also a great place to post working information for eventual migration to the [wiki](https://github.gatech.edu/llerner3/vip/wiki).

### Milestones

### Wiki Pages