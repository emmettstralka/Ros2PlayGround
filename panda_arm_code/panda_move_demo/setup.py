from setuptools import setup

package_name = 'panda_move_demo'

setup(
    name=package_name,
    version='0.1.0',
    packages=[package_name],
    data_files=[
        ('share/ament_index/resource_index/packages', ['resource/' + package_name]),
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='semme',
    maintainer_email='semme@todo.todo',
    description='Python ROS 2 package to move the Panda manipulator with MoveIt',
    license='Apache-2.0',
    tests_require=['pytest'],
    entry_points={
        'console_scripts': [
            'move_arm = panda_move_demo.move_arm:main',
        ],
    },
)
